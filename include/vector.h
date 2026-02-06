#ifndef VECTOR_H
#define VECTOR_H

/* Compiler tricks and hints */
#define INLINE inline
#define RESTRICT restrict
#define STATIC static
#define CONST const

/* Vector length */
#define VECTOR_LENGTH (8)
static const int VECTOR_MASK[VECTOR_LENGTH] = {
    0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80,
};

#endif /* ifdef VECTOR_H*/
