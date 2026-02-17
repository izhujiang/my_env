Disk, Partition, and Filesystem Management

Tools:
    - lsblk
    - fdisk
    - resize2fs


Faq:
1. Resizing partitions on Arch Linux ARM (arm64/aarch64) is generally performed using command-line tools like fdisk, and followed by resize2fs for the filesystem.

    Prerequisites
    - Backup your data: Resizing partitions carries risks.
    - Identify devices: Run lsblk to identify your disk (e.g., /dev/mmcblk0) and root partition (e.g., /dev/mmcblk0p2).

    Method 1: Using Command Line (Recommended for ARM)
    This method involves deleting the partition entry and recreating it with a larger size, which is safe if done correctly without moving the starting sector.
    1) Open fdisk:
        sudo fdisk /dev/mmcblk0
    2) Modify Partition:
        Type p to print the table and note the start sector of your root partition (e.g., /dev/mmcblk0p2).
        Type e to edit partition.
        Type w to write changes and exit.
        Reload Partition Table (or reboot):
        sudo partprobe /dev/mmcblk0
    Resize Filesystem:
        sudo resize2fs /dev/mmcblk0p2

    Method 2: Live System / GParted (If available)
    If you are running from a different drive (e.g., USB), you can use GParted for a GUI approach.
        -- Special Notes for ARM
        - Root Partition Only: If the root partition is at the end of the disk, it is easy to extend. If a swap partition is in the way, it must be deleted or moved.
        - Arch Linux ARM Images: Some images (e.g., Raspberry Pi) have scripts that can resize the partition automatically on the first boot.
        - Moving Partitions: Do not attempt to move the start of the root partition while running, as it will likely corrupt the system. If you need to move the start, use a live USB.
