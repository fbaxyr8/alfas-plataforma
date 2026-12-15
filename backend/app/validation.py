"""Validação dos dados enviados pelos clientes da API."""
import re
from datetime import date

EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
MAX_AGE = 120


def age_on(birth_date, today):
    """Idade, em anos completos, na data indicada."""
    had_birthday = (today.month, today.day) >= (birth_date.month, birth_date.day)
    return today.year - birth_date.year - (0 if had_birthday else 1)


def _text(data, field):
    """Valor de texto sem espaços nas pontas (ou string vazia se não for texto)."""
    value = data.get(field)
    return value.strip() if isinstance(value, str) else ""


def _optional_id(data, field, errors):
    """Identificador opcional de uma tabela de domínio (inteiro positivo ou null)."""
    value = data.get(field)
    if value in (None, ""):
        return None
    if isinstance(value, bool) or not isinstance(value, int) or value <= 0:
        errors[field] = "Valor inválido."
        return None
    return value


def validate_name(name, errors):
    if not 2 <= len(name) <= 120:
        errors["name"] = "O nome deve ter entre 2 e 120 caracteres."


def validate_email(email, field, errors):
    if len(email) > 150 or not EMAIL_RE.match(email):
        errors[field] = "Email inválido."


def validate_password(password, errors):
    """8 a 64 caracteres, com pelo menos uma letra e um algarismo (o bcrypt só usa 72 bytes)."""
    if not 8 <= len(password) <= 64 or len(password.encode("utf-8")) > 72:
        errors["password"] = "A palavra-passe deve ter entre 8 e 64 caracteres."
    elif not (re.search(r"[A-Za-z]", password) and re.search(r"\d", password)):
        errors["password"] = "A palavra-passe deve ter pelo menos uma letra e um algarismo."


def validate_registration(data, today, adult_age):
    """Valida o pedido de registo. Devolve (valores normalizados, erros por campo)."""
    errors = {}
    values = {
        "name": _text(data, "name"),
        "email": _text(data, "email").lower(),
        "password": data.get("password") if isinstance(data.get("password"), str) else "",
        "gender_id": _optional_id(data, "gender_id", errors),
        "schoolyear_id": _optional_id(data, "schoolyear_id", errors),
        "guardian_name": _text(data, "guardian_name"),
        "guardian_email": _text(data, "guardian_email").lower(),
        "birth_date": None,
        "is_minor": False,
    }
    validate_name(values["name"], errors)
    validate_email(values["email"], "email", errors)
    validate_password(values["password"], errors)

    try:
        birth_date = date.fromisoformat(_text(data, "birth_date"))
    except ValueError:
        errors["birth_date"] = "Data de nascimento inválida (formato AAAA-MM-DD)."
    else:
        if birth_date > today or age_on(birth_date, today) > MAX_AGE:
            errors["birth_date"] = "Data de nascimento inválida."
        else:
            values["birth_date"] = birth_date
            values["is_minor"] = age_on(birth_date, today) < adult_age

    if values["is_minor"]:
        # Menores: o pedido de consentimento parental faz parte do registo (US_B005).
        if not 2 <= len(values["guardian_name"]) <= 120:
            errors["guardian_name"] = "Indique o nome do encarregado de educação."
        validate_email(values["guardian_email"], "guardian_email", errors)
        if values["guardian_email"] and values["guardian_email"] == values["email"]:
            errors["guardian_email"] = "O email do encarregado de educação tem de ser diferente do seu."
    return values, errors


# Campos que o utilizador pode alterar no perfil. Email, data de nascimento e palavra-passe
# têm fluxos próprios (confirmação por email e consentimento parental).
PROFILE_FIELDS = ("name", "gender_id", "schoolyear_id", "language_id", "img_url")


def validate_profile_update(data):
    """Valida uma alteração ao perfil. Devolve (campos a alterar, erros por campo)."""
    errors = {field: "Este campo não pode ser alterado no perfil." for field in data if field not in PROFILE_FIELDS}
    values = {}
    if "name" in data:
        values["name"] = _text(data, "name")
        validate_name(values["name"], errors)
    for field in ("gender_id", "schoolyear_id", "language_id"):
        if field in data:
            values[field] = _optional_id(data, field, errors)
    if "language_id" in values and values["language_id"] is None and "language_id" not in errors:
        errors["language_id"] = "Indique o idioma."
    if "img_url" in data:
        url = data["img_url"]
        if url in (None, ""):
            values["img_url"] = None
        elif isinstance(url, str) and len(url) <= 255 and url.startswith(("http://", "https://")):
            values["img_url"] = url.strip()
        else:
            errors["img_url"] = "Endereço de imagem inválido."
    return values, errors
