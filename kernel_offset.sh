#!/bin/sh
# Very dumb shell script to figure out the address to load the kernel at.
#
# The load_offset field of the Image tells us where to load the kernel,
# A real bootloader would read this at run-time.
#
# Old kernels have load_offset in an arbitrary endianness, and the image_size
# fields was res0.
#
# New kernels have little-endian load_offset and image_size fields.
#
# We can tell the two cases apart by inspecting the image_size field. If it is
# zero, we can expect the old offset of 0x80000. If it is non-zero we can read
# load_offset as a little-endian field and use it directly.
#
# Copyright (C) 2014 ARM Limited. All rights reserved.
#
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE.txt file.

KERNEL_IMAGE=$1;

# od reads in native endianness by default, and very few systems have an od
# with endian-swapping support. Read the stream of bytes, and convert from LE
# to a native value using the power of sed.

HEX='\s*\([0-f]\+\)'
SED_LE_TO_CPU="s/$HEX$HEX$HEX$HEX$HEX$HEX$HEX$HEX/\8\7\6\5\4\3\2\1/"

KERNEL_SIZE=$(od -An -N8 -tx1 -j16 ${KERNEL_IMAGE} | sed "$SED_LE_TO_CPU");
KERNEL_LOAD=$(od -An -N8 -tx1 -j8 ${KERNEL_IMAGE} | sed "$SED_LE_TO_CPU");

# Old kernel, load_offset is 0x80000 in arbitrary endianness
if [ "${KERNEL_SIZE}" = "0000000000000000" ]; then
	printf	"0x80000\n";
	return 0;
fi

printf "0x%s\n" "$KERNEL_LOAD"
return 0;
