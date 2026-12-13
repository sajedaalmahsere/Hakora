/*
 * Product form (seller-product-form.jsp): image preview, change and remove.
 *
 * These checks are only for a quick message in the browser.
 * The server checks the image again (ImageStorageService), because browser checks can be skipped.
 */
(function () {
  var input = document.getElementById('imageFile');
  if (!input) return;

  var MAX_SIZE = 5 * 1024 * 1024; // 5 MB, same as ImageStorageService.MAX_SIZE
  var ALLOWED_TYPES = ['image/jpeg', 'image/png', 'image/webp'];

  var preview = document.getElementById('imagePreview');
  var previewImg = document.getElementById('imagePreviewImg');
  var fileName = document.getElementById('imageFileName');
  var picker = document.getElementById('imagePicker');
  var removeFlag = document.getElementById('removeImage');
  var errorBox = document.getElementById('imageClientError');
  var changeBtn = document.getElementById('imageChange');
  var removeBtn = document.getElementById('imageRemove');

  var objectUrl = null; // temporary address of the chosen file, used for the preview

  function showError(message) {
    errorBox.textContent = message;
    errorBox.classList.toggle('hidden', !message);
  }

  function showPreview(src, name) {
    previewImg.src = src;
    fileName.textContent = name;
    preview.classList.remove('hidden');
    preview.classList.add('flex');
    picker.classList.add('hidden');
    picker.classList.remove('flex');
  }

  function showPicker() {
    previewImg.removeAttribute('src');
    preview.classList.add('hidden');
    preview.classList.remove('flex');
    picker.classList.remove('hidden');
    picker.classList.add('flex');
  }

  function forgetChosenFile() {
    input.value = ''; // nothing will be uploaded
    if (objectUrl) {
      URL.revokeObjectURL(objectUrl);
      objectUrl = null;
    }
  }

  input.addEventListener('change', function () {
    var file = input.files && input.files[0];
    if (!file) return; // the seller closed the file window without choosing

    if (ALLOWED_TYPES.indexOf(file.type) === -1) {
      forgetChosenFile();
      showError('نوع الملف غير مدعوم. اختر صورة JPG أو PNG أو WEBP.');
      return;
    }
    if (file.size > MAX_SIZE) {
      forgetChosenFile();
      showError('حجم الصورة كبير جداً. الحد الأقصى 5 ميغابايت.');
      return;
    }

    showError('');
    if (objectUrl) URL.revokeObjectURL(objectUrl);
    objectUrl = URL.createObjectURL(file); // show the file without uploading it yet
    showPreview(objectUrl, file.name);
  });

 // "Change": open the camera again. A new photo replaces the old one when the form is saved.
  changeBtn.addEventListener('click', function () {
    document.dispatchEvent(new Event('product-camera-open'));
  });

  // "Remove": no image at all. On the edit page this also removes the saved image when the form is saved.
  removeBtn.addEventListener('click', function () {
    forgetChosenFile();
    removeFlag.value = 'true';
    showError('');
    showPicker();
  });
})();
