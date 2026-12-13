/*
 * Product form (seller-product-form.jsp): the seller takes the product photo with the camera.
 * There is no "choose a file" window. The photo is taken here and put into the hidden file input "imageFile",
 * so the form is sent to the server exactly like before, and product-image.js shows the preview.
 *
 * The camera works on https:// pages and on http://localhost. On any other http:// page the browser hides the
 * camera, so we use the phone's own camera app instead (<input capture>).
 */
(function () {
  var input = document.getElementById('imageFile');
  var box = document.getElementById('cameraBox');
  if (!input || !box) return;

  var video = document.getElementById('cameraVideo');
  var canvas = document.getElementById('cameraCanvas');
  var openBtn = document.getElementById('imagePicker');
  var snapBtn = document.getElementById('cameraSnap');
  var cancelBtn = document.getElementById('cameraCancel');
  var errorBox = document.getElementById('imageClientError');

  var MAX_SIDE = 1600; // the photo is made smaller than this, so it stays far below the 5 MB limit
  var stream = null;
  var hasCamera = !!(navigator.mediaDevices && navigator.mediaDevices.getUserMedia);

  function showError(message) {
    errorBox.textContent = message;
    errorBox.classList.toggle('hidden', !message);
  }

  function messageFor(error) {
    if (error && (error.name === 'NotAllowedError' || error.name === 'SecurityError')) {
      return 'لم يتم السماح باستخدام الكاميرا. اسمح بالوصول للكاميرا من إعدادات المتصفح ثم حاول مرة أخرى.';
    }
    if (error && (error.name === 'NotFoundError' || error.name === 'OverconstrainedError')) {
      return 'لم نجد كاميرا في هذا الجهاز.';
    }
    if (error && error.name === 'NotReadableError') {
      return 'الكاميرا مستخدمة من تطبيق آخر. أغلقه ثم حاول مرة أخرى.';
    }
    return 'تعذّر تشغيل الكاميرا. حاول مرة أخرى.';
  }

  function stopCamera() {
    if (stream) {
      stream.getTracks().forEach(function (track) { track.stop(); }); // switches the camera light off
      stream = null;
    }
    video.srcObject = null;
    box.classList.add('hidden');
    box.classList.remove('flex');
  }

  function startCamera() {
    showError('');
    if (stream) return; // already open

    if (!hasCamera) {
      // Not a secure page: use the phone's camera app. (On a computer this opens the file window.)
      input.setAttribute('capture', 'environment');
      input.click();
      return;
    }

    navigator.mediaDevices
      .getUserMedia({ video: { facingMode: { ideal: 'environment' } }, audio: false }) // the back camera on phones
      .then(function (s) {
        stream = s;
        video.srcObject = s;
        box.classList.remove('hidden');
        box.classList.add('flex');
      })
      .catch(function (error) {
        showError(messageFor(error));
      });
  }

  function snap() {
    if (!video.videoWidth) return; // the camera is not ready yet

    var scale = Math.min(1, MAX_SIDE / Math.max(video.videoWidth, video.videoHeight));
    canvas.width = Math.round(video.videoWidth * scale);
    canvas.height = Math.round(video.videoHeight * scale);
    canvas.getContext('2d').drawImage(video, 0, 0, canvas.width, canvas.height);

    canvas.toBlob(function (blob) {
      if (!blob) {
        showError('تعذّر التقاط الصورة. حاول مرة أخرى.');
        return;
      }
      // Put the photo into the file input, as if the seller had chosen it
      var file = new File([blob], 'product-photo.jpg', { type: 'image/jpeg' });
      var transfer = new DataTransfer();
      transfer.items.add(file);
      input.files = transfer.files;

      stopCamera();
      input.dispatchEvent(new Event('change', { bubbles: true })); // product-image.js checks it and shows the preview
    }, 'image/jpeg', 0.85);
  }

  openBtn.addEventListener('click', startCamera);
  document.addEventListener('product-camera-open', startCamera); // the "Change photo" button (product-image.js)
  snapBtn.addEventListener('click', snap);
  cancelBtn.addEventListener('click', stopCamera);
  window.addEventListener('pagehide', stopCamera);               // never leave the camera on
  if (input.form) input.form.addEventListener('submit', stopCamera);
})();