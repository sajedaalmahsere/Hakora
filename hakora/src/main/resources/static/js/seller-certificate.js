/*
 * Store profile (seller-store.jsp): the «الشهادة الصحية» box.
 *
 *  - The box is shown only while «منتج منزلي» is chosen (on page load, when the radio changes, and after errors).
 *  - Choose / change / remove the file, and remove (or undo removing) the saved certificate.
 *
 * These checks are only for a quick message in the browser.
 * The server checks the file again (CertificateService), because browser checks can be skipped.
 */
(function () {
  var box = document.getElementById('certBox');
  var input = document.getElementById('certificateFile');
  if (!box || !input) return;

  var MAX_SIZE = 5 * 1024 * 1024; // 5 MB, same as CertificateService.MAX_SIZE
  var ALLOWED_TYPES = ['application/pdf', 'image/jpeg', 'image/png', 'image/webp'];

  var removeFlag = document.getElementById('removeCertificate');
  var saved = document.getElementById('certSaved');        // only there when a certificate is saved
  var removedNote = document.getElementById('certRemoved'); // only there when a certificate is saved
  var chosen = document.getElementById('certChosen');
  var chosenName = document.getElementById('certChosenName');
  var picker = document.getElementById('certPicker');
  var errType = document.getElementById('certErrType');
  var errSize = document.getElementById('certErrSize');

  /** Show or hide an element that uses the "flex" layout. */
  function show(element, visible) {
    if (!element) return;
    element.classList.toggle('hidden', !visible);
    element.classList.toggle('flex', visible);
  }

  /** Shows the right part: the chosen file, the saved certificate, or the dashed choose box. */
  function render() {
    var hasChosen = input.files && input.files.length > 0;
    var removed = removeFlag.value === 'true';
    chosenName.textContent = hasChosen ? input.files[0].name : '';
    show(chosen, hasChosen);
    show(saved, !hasChosen && !removed);
    show(removedNote, !hasChosen && removed);
    show(picker, !hasChosen && (!saved || removed));
  }

  /** The box is only for «منتج منزلي». */
  function updateBox() {
    var home = document.querySelector('input[name="sellerType"][value="HOME_PRODUCER"]');
    show(box, home !== null && home.checked);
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
    if (!file) {
      render();
      return; // the seller closed the file window without choosing
    }
    hideErrors();
    if (ALLOWED_TYPES.indexOf(file.type) === -1) {
      input.value = ''; // nothing will be uploaded
      errType.classList.remove('hidden');
    } else if (file.size > MAX_SIZE) {
      input.value = '';
      errSize.classList.remove('hidden');
    }
    render();
  });

  picker.addEventListener('click', openFileWindow);
  document.getElementById('certChosenChange').addEventListener('click', openFileWindow);

  // Remove the chosen file (not uploaded yet): back to the saved certificate or the choose box
  document.getElementById('certChosenRemove').addEventListener('click', function () {
    input.value = '';
    hideErrors();
    render();
  });

  // The saved certificate: change it, remove it, or undo the removing
  if (saved) {
    document.getElementById('certChange').addEventListener('click', openFileWindow);
    document.getElementById('certRemove').addEventListener('click', function () {
      removeFlag.value = 'true';
      render();
    });
    document.getElementById('certUndo').addEventListener('click', function () {
      removeFlag.value = 'false';
      render();
    });
  }

  var radios = document.querySelectorAll('input[name="sellerType"]');
  for (var i = 0; i < radios.length; i++) {
    radios[i].addEventListener('change', updateBox);
  }

  updateBox();
  render();
})();
