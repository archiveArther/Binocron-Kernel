#include <vfs.h>
#include <mem.h>
#include <string.h>

static vfs_node_t* root = 0;
static u32 file_count = 0;

void vfs_init(void) {
    root = 0;
    file_count = 0;
}

vfs_node_t* vfs_create(const char* name) {
    vfs_node_t* node = (vfs_node_t*)kmalloc(sizeof(vfs_node_t));
    if (!node) return 0;
    memset(node, 0, sizeof(vfs_node_t));
    size_t len = strlen(name);
    if (len > 31) len = 31;
    memcpy(node->name, name, len);
    node->next = root;
    root = node;
    file_count++;
    return node;
}

vfs_node_t* vfs_find(const char* name) {
    vfs_node_t* cur = root;
    while (cur) {
        if (!strcmp(cur->name, name)) return cur;
        cur = cur->next;
    }
    return 0;
}

int vfs_write(const char* name, const void* data, u32 size) {
    vfs_node_t* node = vfs_find(name);
    if (!node) node = vfs_create(name);
    if (!node) return 0;
    if (node->data) kfree(node->data);
    node->data = (u8*)kmalloc(size);
    if (!node->data) return 0;
    memcpy(node->data, data, size);
    node->size = size;
    return 1;
}

int vfs_read(const char* name, void* buf, u32 size) {
    vfs_node_t* node = vfs_find(name);
    if (!node || !node->data) return 0;
    u32 to_read = (size < node->size) ? size : node->size;
    memcpy(buf, node->data, to_read);
    return to_read;
}

u32 vfs_count(void) { return file_count; }
