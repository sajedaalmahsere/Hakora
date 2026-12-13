/*
 * The «الشهادة الصحية» box (partials/certificate-box.jsp) on the store profile and the product form.
 * The certificate is REQUIRED for home producers.
 *
 *  - Store profile: the box is shown only while «منتج منزلي» is chosen (on load, when the radio changes, after errors).
 *    Product form: the box is only on the page for home producers, so it is always shown.
 *  - Choose / change / remove the NEW file. The expiry date field goes with the new file.
 *
 * These checks are only for a quick message in the browser.
 * The server checks everything again (SellerController.checkCertificate), because browser checks can be skipped.
 */
(function () {
  var box = document.getElementById('certBox');
  var input = document.getElementById('certificateFile');
  if (!box || !input) return;

  var MAX_SIZE = 5 * 1024 * 1024; // 5 MB, same as CertificateService.MAX_SIZE
  var ALLOWED_TYPES = ['application/pdf', 'image/jpeg', 'image/png', 'image/webp'];

  var fields = document.getElementById('certFields');
  var saved = document.getElementById('certSaved');    // only there when a certificate is saved
  var changeBtn = document.getElementById('certChange'); // only there when the saved one is still valid
  var chosen = document.getElementById('certChosen');
  var chosenName = document.getElementById('certChosenName');
  var picker = document.getElementById('certPicker');
  var dateGroup = document.getElementById('certDate');
  var errType = document.getElementById('certErrType');
  var errSize = document.getElementById('certErrSize');

  // "open" (from the server) = no valid certificate yet, or the form came back with an error:
  // the choose box and the date field must be visible.
  var open = fields.getAttribute('data-open') === 'true';

  /** Show or hide an element that uses the "flex" layout. */
  function show(element, visible) {
    if (!element) return;
    element.classList.toggle('hidden', !visible);
    element.classList.toggle('flex', visible);
  }

  /** Shows the right parts: the saved certificate, the chosen file, the choose box and the date. */
  function render() {
    var hasChosen = input.files && input.files.length > 0;
    chosenName.textContent = hasChosen ? input.files[0].name : '';
    show(chosen, hasChosen);
    show(saved, !hasChosen);
    show(picker, !hasChosen && open);
    show(dateGroup, hasChosen || open);
  }

  /** Store profile only: the box is for «منتج منزلي». */
  function updateBox() {
    var home = document.querySelector('input[name="sellerType"][value="HOME_PRODUCER"]');
    if (home === null) return; // product form: no type radios, the box stays shown
    show(box, home.checked);
  }

  function hideErrors() {
    errType.classList.add('hidden');
    errSize.classList.add('hidden');
  }

  function openFileWindow() {
    input.click();
  }

  input.addEventListener('change', function () {
    var file = input.files && input.files[0];
    if (file) {
      hideErrors();
      if (ALLOWED_TYPES.indexOf(file.type) === -1) {
        input.value = ''; // nothing will be uploaded
        errType.classList.remove('hidden');
      } else if (file.size > MAX_SIZE) {
        input.value = '';
        errSize.classList.remove('hidden');
      }
    }
    render();
  });

  picker.addEventListener('click', openFileWindow);
  document.getElementById('certChosenChange').addEventListener('click', openFileWindow);
  if (changeBtn) {
    changeBtn.addEventListener('click', openFileWindow);
  }

  // Remove the chosen file (not uploaded yet): back to the saved certificate or the choose box
  document.getElementById('certChosenRemove').addEventListener('click', function () {
    input.value = '';
    hideErrors();
    render();
  });

  var radios = document.querySelectorAll('input[name="sellerType"]');
  for (var i = 0; i < radios.length; i++) {
    radios[i].addEventListener('change', updateBox);
  }

  updateBox();
  render();
})();
