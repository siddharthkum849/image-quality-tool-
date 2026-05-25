<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>Image Quality Tool</title>

<style>
    *{
        margin:0;
        padding:0;
        box-sizing:border-box;
        font-family:Arial, sans-serif;
    }

    body{
        background:#111827;
        color:white;
        min-height:100vh;
        display:flex;
        justify-content:center;
        align-items:center;
        padding:20px;
    }

    .container{
        width:100%;
        max-width:700px;
        background:#1f2937;
        padding:30px;
        border-radius:20px;
        box-shadow:0 0 20px rgba(0,0,0,0.4);
    }

    h1{
        text-align:center;
        margin-bottom:20px;
    }

    .upload-box{
        border:2px dashed #4b5563;
        padding:30px;
        text-align:center;
        border-radius:15px;
        margin-bottom:20px;
    }

    input[type="file"]{
        margin-top:10px;
    }

    .controls{
        margin:20px 0;
    }

    label{
        display:block;
        margin-bottom:10px;
        font-size:18px;
    }

    input[type="range"]{
        width:100%;
    }

    .buttons{
        display:flex;
        gap:15px;
        margin-top:20px;
    }

    button{
        flex:1;
        padding:12px;
        border:none;
        border-radius:10px;
        cursor:pointer;
        font-size:16px;
        font-weight:bold;
        transition:0.3s;
    }

    .compress{
        background:#ef4444;
        color:white;
    }

    .enhance{
        background:#22c55e;
        color:white;
    }

    button:hover{
        opacity:0.85;
    }

    canvas{
        width:100%;
        margin-top:20px;
        border-radius:10px;
        background:white;
    }

    .download-btn{
        display:block;
        margin-top:20px;
        background:#3b82f6;
        color:white;
        text-align:center;
        padding:12px;
        border-radius:10px;
        text-decoration:none;
        font-weight:bold;
    }

    .info{
        margin-top:10px;
        text-align:center;
        color:#d1d5db;
    }
</style>
</head>

<body>

<div class="container">

    <h1>Image Quality Reducer & Enhancer</h1>

    <div class="upload-box">
        <p>Select an Image</p>
        <input type="file" id="imageInput" accept="image/*">
    </div>

    <div class="controls">
        <label>
            Quality:
            <span id="qualityValue">80</span>%
        </label>

        <input type="range" id="qualitySlider" min="10" max="100" value="80">
    </div>

    <div class="buttons">
        <button class="compress" onclick="processImage('compress')">
            Reduce Quality
        </button>

        <button class="enhance" onclick="processImage('enhance')">
            Increase Quality
        </button>
    </div>

    <canvas id="canvas"></canvas>

    <a id="downloadBtn" class="download-btn" style="display:none;">
        Download Image
    </a>

    <div class="info" id="info"></div>

</div>

<script>
const imageInput = document.getElementById("imageInput");
const qualitySlider = document.getElementById("qualitySlider");
const qualityValue = document.getElementById("qualityValue");
const canvas = document.getElementById("canvas");
const ctx = canvas.getContext("2d");
const downloadBtn = document.getElementById("downloadBtn");
const info = document.getElementById("info");

let uploadedImage = null;

qualitySlider.addEventListener("input", () => {
    qualityValue.textContent = qualitySlider.value;
});

imageInput.addEventListener("change", (e) => {
    const file = e.target.files[0];

    if(!file) return;

    const reader = new FileReader();

    reader.onload = function(event){
        uploadedImage = new Image();

        uploadedImage.onload = function(){
            canvas.width = uploadedImage.width;
            canvas.height = uploadedImage.height;

            ctx.drawImage(uploadedImage, 0, 0);
        }

        uploadedImage.src = event.target.result;
    }

    reader.readAsDataURL(file);
});

function processImage(type){

    if(!uploadedImage){
        alert("Please upload an image first.");
        return;
    }

    ctx.clearRect(0,0,canvas.width,canvas.height);

    ctx.filter = type === "enhance"
        ? "contrast(110%) saturate(120%) sharpen(1)"
        : "blur(0.3px)";

    ctx.drawImage(uploadedImage,0,0);

    let quality =
        type === "compress"
        ? qualitySlider.value / 100
        : 1;

    const imageURL = canvas.toDataURL("image/jpeg", quality);

    downloadBtn.href = imageURL;
    downloadBtn.download =
        type === "compress"
        ? "compressed-image.jpg"
        : "enhanced-image.jpg";

    downloadBtn.style.display = "block";

    info.innerHTML =
        type === "compress"
        ? "Image quality reduced successfully."
        : "Image quality enhanced successfully.";
}
</script>

</body>
</html>
