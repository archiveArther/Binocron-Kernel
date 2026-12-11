#ifndef _VFS_H
#define _VFS_H
#include <types.h>
typedef struct vfs_node {
    char name[32];
    u32 size;
    u8* data;
    struct vfs_node* next;
} vfs_node_t;
void vfs_init(void);
vfs_node_t* vfs_create(const char* name);
vfs_node_t* vfs_find(const char* name);
int vfs_write(const char* name, const void* data, u32 size);
int vfs_read(const char* name, void* buf, u32 size);
u32 vfs_count(void);
#endif
