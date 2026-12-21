<?php

const AUTH_STATES = [
    'Johor', 'Kedah', 'Kelantan', 'Melaka', 'Negeri Sembilan', 'Pahang', 'Penang', 'Perak',
    'Perlis', 'Sabah', 'Sarawak', 'Selangor', 'Terengganu', 'Kuala Lumpur', 'Labuan', 'Putrajaya',
];

function auth_profile_input(): array
{
    $values = [];
    foreach (['full_name', 'email', 'contact_number', 'address_line', 'postcode', 'city', 'state'] as $field) {
        $values[$field] = trim(auth_post_string($field));
    }
    $values['email'] = strtolower($values['email']);
    return $values;
}

// Check the same contact and delivery fields for registration and profile edits.
function auth_validate_profile(array $values): array
{
    $errors = [];
    if (!preg_match("~^(?=.*\\p{L})[\\p{L} '.@/]{3,100}$~uD", $values['full_name'])) {
        $errors[] = 'Enter a full name of 3 to 100 characters using letters, spaces, or the punctuation shown.';
    }
    if (!auth_valid_email($values['email'])) {
        $errors[] = 'Enter a valid email address of up to 100 characters.';
    }
    if (!preg_match('/^(?:0|\+?60)1[0-9]{8,9}$/D', $values['contact_number'])) {
        $errors[] = 'Enter a valid Malaysian mobile number.';
    }
    if (!preg_match('/^.{10,200}$/usD', $values['address_line'])) {
        $errors[] = 'Enter a delivery address of 10 to 200 characters.';
    }
    if (!preg_match('/^[0-9]{5}$/D', $values['postcode'])) {
        $errors[] = 'Enter a five-digit postcode.';
    }
    if (!preg_match('/^.{1,50}$/uD', $values['city'])) {
        $errors[] = 'Enter a city of up to 50 characters.';
    }
    if (!in_array($values['state'], AUTH_STATES, true)) {
        $errors[] = 'Select a Malaysian state or federal territory.';
    }
    return $errors;
}

const PASSWORD_GUIDE = 'Use 15 to 64 characters (up to 72 bytes). Try several unrelated words with spaces. Numbers and symbols are optional.';

// Keep the password rules in one place for all forms.
function auth_valid_new_password(string $password): bool
{
    return strlen($password) <= 72 && preg_match('/\A(?=.*\S)[^\x00\r\n]{15,64}\z/u', $password) === 1;
}
