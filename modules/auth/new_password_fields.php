<div class="mb-3">
    <label class="form-label" for="password">New password</label>
    <input class="form-control" type="password" id="password" name="password"
           autocomplete="new-password" minlength="15" maxlength="64" aria-describedby="password-help" required>
    <div class="form-text" id="password-help"><?= auth_escape(PASSWORD_GUIDE) ?></div>
</div>
<div class="mb-3">
    <label class="form-label" for="confirm_password">Confirm new password</label>
    <input class="form-control" type="password" id="confirm_password" name="confirm_password"
           autocomplete="new-password" minlength="15" maxlength="64" required>
</div>
<label class="d-block mb-3">
    <input type="checkbox" class="form-check-input me-1" id="show-passwords"> Show passwords
</label>
<script>
document.getElementById('show-passwords').addEventListener('change', function () {
    for (const input of this.form.querySelectorAll('input[autocomplete$="-password"]')) {
        input.type = this.checked ? 'text' : 'password';
    }
});
</script>
