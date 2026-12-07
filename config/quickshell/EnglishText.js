.pragma library

// Substitute values into English labels without changing number formatting.
function format(text, a0, a1, a2) {
    if (a0 !== undefined) text = text.split("{0}").join(a0);
    if (a1 !== undefined) text = text.split("{1}").join(a1);
    if (a2 !== undefined) text = text.split("{2}").join(a2);
    return text;
}
