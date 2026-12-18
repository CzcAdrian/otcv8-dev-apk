#include "../../src/framework/platform/androidcontacts.h"
#include <cassert>

int main() {
    AndroidContacts c;
    assert(c.begin(7, true) == c.Pad);
    assert(c.begin(3, false) == c.Primary);
    assert(c.begin(7, false) == c.Invalid);
    assert(c.end(7) == c.Pad && c.find(3) == c.Primary);
    assert(c.begin(9, true) == c.Pad);
    assert(c.begin(10, true) == c.Invalid);
    assert(c.begin(11, false) == c.Second);
    assert(c.end(3) == c.Primary && c.find(11) == c.Second);
    assert(c.end(3) == c.Invalid && c.active(c.Pad));
    assert(c.begin(3, false) == c.Primary);
    assert(c.begin(4, false) == c.Third);
    assert(c.begin(5, false) == c.Invalid);
    c = AndroidContacts();
    assert(c.end(9) == c.Invalid && !c.active(c.Pad));
}
