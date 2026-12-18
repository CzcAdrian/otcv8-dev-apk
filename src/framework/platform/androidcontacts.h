#pragma once

// Android pointer indices can change after POINTER_UP. Keep ownership by ID.
class AndroidContacts {
public:
    enum { Invalid = -1, Primary, Second, Third, Pad, Count };
    int find(int id) const {
        for (int i = 0; i < Count; ++i)
            if (id >= 0 && ids[i] == id) return i;
        return Invalid;
    }
    int begin(int id, bool pad) {
        if (id < 0 || find(id) != Invalid) return Invalid;
        for (int i = pad ? Pad : Primary; i < (pad ? Count : Pad); ++i) {
            if (ids[i] == Invalid) {
                ids[i] = id;
                return i;
            }
        }
        return Invalid;
    }
    int end(int id) {
        int slot = find(id);
        if (slot != Invalid) ids[slot] = Invalid;
        return slot;
    }
    bool active(int slot) const { return ids[slot] != Invalid; }
private:
    int ids[Count] = {Invalid, Invalid, Invalid, Invalid};
};
