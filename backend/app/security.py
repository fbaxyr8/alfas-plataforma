"""Funções de segurança: hash das palavras-passe com bcrypt (RNF15)."""
import bcrypt


def hash_password(password):
    """Devolve o hash bcrypt da palavra-passe, para guardar em users.password."""
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def check_password(password, password_hash):
    """Indica se a palavra-passe corresponde ao hash guardado."""
    return bcrypt.checkpw(password.encode("utf-8"), password_hash.encode("utf-8"))
