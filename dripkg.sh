#!/bin/bash

#######################################################################
# This is the DRI packaging script. It takes a compiled tree and
# packages up the correct files for the kernel, DRI and libGL modules.
#
#   Frank Worsley   <fworsley@shaw.ca>
#   Alan Hourihane  <alanh@fairlite.demon.co.uk>
#   David Dawes     <dawes@tungstengraphics.com>
#
# Copyright (c) 2002 Frank Worsley
# Copyright (c) 2002, 2003 Alan Hourihane
# Copyright (c) 2003 David Dawes
#
#######################################################################
#
# Permission to use, copy, modify, distribute, and sell this software and its
# documentation for any purpose is hereby granted without fee, provided that
# the above copyright notice appear in all copies and that both that
# copyright notice and this permission notice appear in supporting
# documentation.
#
# The above copyright notice and this permission notice shall be included
# in all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
# OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
# MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
# IN NO EVENT SHALL THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR
# OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
# ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
# OTHER DEALINGS IN THE SOFTWARE.
#
#######################################################################

# Usage:
#
# dripkg.sh <cvsdir> <driver> <arch> <format> <pkgname>
#
# <driver> is one of the following... R128, RADEON, MGA, TDFX, I810
# <format> is one of the following... TAR, RPM, DEB, TGZ, RH7
# <arch> can be anything really, usually i386, ppc, alpha, etc.....

#######################################################################
# This script automatically packages the DRI 2D/3D drivers and
# kernel modules. Simply run the script and give it arguments
# and it will create a package of the modules.
#######################################################################


###########################################################
# GENERAL VARIABLES
###########################################################

# CVS Variables
CVS_DIR=$1
CVS_DRV_DIR="$CVS_DIR/xc/programs/Xserver/hw/xfree86/drivers"
CVS_DRM_DIR="$CVS_DIR/xc/programs/Xserver/hw/xfree86/os-support/linux/drm/kernel"
CVS_SHARED_DRM_DIR="$CVS_DIR/xc/programs/Xserver/hw/xfree86/os-support/shared/drm/kernel"
CVS_DRI_DIR="$CVS_DIR/xc/lib/GL/mesa/src/drv"
CVS_LIB_DIR="$CVS_DIR/xc/lib"
CVS_CORE_DIR="$CVS_DIR/xc/programs/Xserver"
CVS_AGPGART_DIR="$CVS_DIR/agpgart"
OS_NAME=`uname -s`

# Optional things to include in the package:

#EXTMODULES="$CVS_CORE_DIR/GL/libglx.a \
#	    $CVS_CORE_DIR/GL/mesa/src/libGLcore.a \
#	    $CVS_CORE_DIR/GL/dri/libdri.a"
#EXTMODULES="$CVS_CORE_DIR/GL/dri/libdri.a"
#OSMODULES="$CVS_CORE_DIR/hw/xfree86/os-support/linux/drm/libdrm.a"

# Set these if other modules need to be installed (see above examples).
EXTMODULES=""
OSMODULES=""
MISCMODULES=""

INCLUDE_GL_LIBRARY=n

# Automatic build flags


# Package Directory
# Other package variables are defined in the create functions.
PKG_DIR="dripkg"


# Package Formats / Distributions
declare -a FORMATS=("TAR" "RPM" "DEB" "TGZ" "RH7")

TAR_DESC="Generic Tarball"
TAR_FUNC="create_tar"

RPM_DESC="Generic RPM"
RPM_FUNC="create_rpm"

DEB_DESC="Debian DEB"
DEB_FUNC="create_deb"

TGZ_DESC="Slackware TGZ"
TGZ_FUNC="create_tgz"

RH7_DESC="RedHat 7 RPM"
RH7_FUNC="create_rh7rpm"

###########################################################
# DRIVER VARIABLES
###########################################################

# Available Driver Names
# If you add a driver here make sure it has corresponging 
# variables defined below.
declare -a DRIVERS=("R128" "RADEON" "MGA" "TDFX" "I810" "I830")

# Variables for selected driver
# These will later be filled in with the values of whatever driver the user selects.

DRV_CVS_DIR=""				# driver CVS source dir
DRV_CVS_DRI=""				# mesa driver CVS source dir
DRV_ID=""				# driver internal script ID
DRV_NAME=""				# driver name
DRV_DESC=""				# driver description
DRV_COMMAND=""				# driver specific commands
DRV_MODULES=""				# driver kernel modules

# if there is a space between some of these leave it set (needed by create_tar) !

DRV_VERSION=" "				# driver version
DRV_ARCH=""				# driver target architecture
DRV_PKG_TYPE=""				# driver package type (RPM, TAR, etc)
DRV_PKG_DESC=""				# driver package description
DRV_PKG_NAME=""				# driver package file name
DRV_BUILD_DESC=" "			# special build description
DRV_BUILD_TAG=""			# special build tag (for filename)

# TDFX Driver Variables
TDFX_ID=1
TDFX_NAME="tdfx"
TDFX_DESC="3Dfx Banshee & Voodoo 3/4/5 Driver"
TDFX_CVS_DIR="$CVS_DRV_DIR/tdfx"
TDFX_CVS_DRI="$CVS_DRI_DIR/tdfx"
TDFX_MODULES="tdfx"
TDFX_COMMAND=""

# ATI Rage128 Driver Variables
R128_ID=2
R128_NAME="rage128"
R128_DESC="ATI Rage 128 (Pro) Driver"
R128_CVS_DIR="$CVS_DRV_DIR/ati"
R128_CVS_DRI="$CVS_DRI_DIR/r128"
R128_MODULES="r128"
R128_COMMAND=""

# ATI Radeon Driver Variables
RADEON_ID=3
RADEON_NAME="radeon"
RADEON_DESC="ATI Radeon Driver"
RADEON_CVS_DIR="$CVS_DRV_DIR/ati"
RADEON_CVS_DRI="$CVS_DRI_DIR/radeon"
RADEON_MODULES="radeon"
RADEON_COMMAND=""

# MGA Driver Variables
MGA_ID=4
MGA_NAME="mga"
MGA_DESC="Matrox G200/400/450 Driver"
MGA_CVS_DIR="$CVS_DRV_DIR/mga"
MGA_CVS_DRI="$CVS_DRI_DIR/mga"
MGA_MODULES="mga"
MGA_COMMAND=""

# I810 Driver Variables
I810_ID=5
I810_NAME="i810"
I810_DESC="Intel i810/i815 Driver"
I810_CVS_DIR="$CVS_DRV_DIR/i810"
I810_CVS_DRI="$CVS_DRI_DIR/i810"
I810_MODULES="i810"
I810_COMMAND=""

# I830 Driver Variables
I830_ID=6
I830_NAME="i830"
I830_DESC="Intel 830M/845G/852GM/855GM/865G Driver"
I830_CVS_DIR="$CVS_DRV_DIR/i810"
I830_CVS_DRI="$CVS_DRI_DIR/i830"
I830_MODULES="i830"
I830_COMMAND=""


###########################################################
# GENERAL FUNCTIONS
###########################################################

print_logo() {

	################################################################
	# This function prints a DRI logo and a general text header.
	################################################################

	clear
	echo ""
	echo "DIRECT RENDERING OPEN SOURCE PROJECT  -  DRIVER PACKAGING SCRIPT"
	echo ""
	echo "[ http://dri.sourceforge.net ]"
	echo ""
	echo "=========================================================================="
	echo ""
}

###########################################################
# PACKAGE CREATE FUNCTIONS
###########################################################

create_tar() {

	#####################################################################
	# Creates a generic tarball.
	#####################################################################

	local PKG_DRV_DIR="$PKG_DIR/$DRV_NAME"
	local PKG_DRM_DIR="$PKG_DIR/drm"
	local PKG_GL_DIR="$PKG_DIR/GL"
	local PKG_CORE_DIR="$PKG_DIR/core"
	local PKG_AGPGART_DIR="$PKG_DIR/agpgart"

	# Check automatic build
	if [ $2 ]; then
	print_logo
	echo "The following will be included in the tarball if found"
	echo "in the current directory:"
	echo ""
	echo "	install.sh	(this should definitely be included)"
	echo "	README"
	echo "	INSTALL"
	echo "	RELNOTES"
	echo "  kernel-modules/"
	echo ""
	echo "Press ENTER to continue or CTRL-C to abort."
	read KEY
	fi
	
	print_logo

	# Copy driver sources
	if [ ! -e "$DRV_CVS_DIR" ]; then
		echo "Error: 2D/3D driver directory does not exist."
		exit 127;
	fi
	echo -n "Creating $DRV_NAME package..."
	echo -n "Copying 2D/3D driver modules..."
	mkdir -p $PKG_DRV_DIR
	cp -r -f $DRV_CVS_DIR/*drv.o $PKG_DRV_DIR
	cp -r -f $DRV_CVS_DRI/*dri.so $PKG_DRV_DIR
	echo "done"

	# Copy DRM sources
	if [ ! -e "$CVS_DRM_DIR" ]; then
		echo "Error: DRM kernel module source directory does no exist."
		exit 127;
	fi
	echo -n "Copying DRM kernel module sources..."
	mkdir -p $PKG_DRM_DIR
	cp -f $CVS_DRM_DIR/Makefile.linux $PKG_DRM_DIR
	cp -f $CVS_DRM_DIR/Makefile.kernel $PKG_DRM_DIR
	cp -f $CVS_DRM_DIR/picker.c $PKG_DRM_DIR
	cp -f $CVS_DRM_DIR/drm*.[ch] $PKG_DRM_DIR
	cp -f $CVS_DRM_DIR/$DRV_NAME*.[ch] $PKG_DRM_DIR
	# Get files from the shared directory
	if [ -d "$CVS_SHARED_DRM_DIR" ]; then
		for i in "$CVS_SHARED_DRM_DIR"/*.[ch]; do
			case `basename $i` in
			dri*.[ch]|$DRV_NAME*.[ch])
				cp -f $i $PKG_DRM_DIR
				;;
			esac
		done
	fi
	echo "done"

	if [ $INCLUDE_GL_LIBRARY = y ]; then
		# Copy GL library
		if [ ! -e "$CVS_LIB_DIR" ]; then
			echo "Error: lib source directory does not exist."
			exit 127;
		fi
		echo -n "Copying GL library..."
		mkdir -p $PKG_GL_DIR
		cp -f $CVS_LIB_DIR/GL/GL/libGL.so.1.2 $PKG_GL_DIR
		cp -f $CVS_LIB_DIR/GLU/libGLU.so.1.3 $PKG_GL_DIR
		echo "done"
	fi

	if [ X"$EXTMODULES" != X ]; then
		# Copy extension modules
		if [ ! -e "$CVS_CORE_DIR" ]; then
			echo "Error: core source directory does not exist."
			exit 127;
		fi
		echo -n "Copying required extension modules..."
		mkdir -p $PKG_CORE_DIR/extensions
		cp -f $EXTMODULES $PKG_CORE_DIR/extensions
		echo "done"
	fi

	if [ X"$OSMODULES" != X ]; then
		# Copy OS-specific modules
		if [ ! -e "$CVS_CORE_DIR" ]; then
			echo "Error: core source directory does not exist."
			exit 127;
		fi
		echo -n "Copying required OS modules..."
		mkdir -p $PKG_CORE_DIR/os
		cp -f $OSMODULES $PKG_CORE_DIR/os
		echo "done"
	fi

	if [ X"$MISCMODULES" != X ]; then
		# Copy misc modules
		if [ ! -e "$CVS_CORE_DIR" ]; then
			echo "Error: core source directory does not exist."
			exit 127;
		fi
		echo -n "Copying required misc modules..."
		mkdir -p $PKG_CORE_DIR/misc
		cp -f $MISCMODULES $PKG_CORE_DIR/misc
		echo "done"
	fi

	# Copy agpgart source
	if [ ! -e "$CVS_AGPGART_DIR" ]; then
		echo "Warning: agpgart source directory does not exist. Ignoring"
	else
		echo -n "Copying agpgart driver source..."
		mkdir -p $PKG_AGPGART_DIR
		rm -f $CVS_AGPGART_DIR/linux
		cp -r -L -f $CVS_AGPGART_DIR/* $PKG_AGPGART_DIR
		rm -f $PKG_AGPGART_DIR/*.o
		rm -f $PKG_AGPGART_DIR/testgart
		echo "done"
	fi

	# Execute Driver Specific Commands
	echo -n "Running driver specific commands..."
	`$DRV_COMMAND`
	echo "done"
	
	# Create package ...
	
	echo -n "Copying optional files..."
	
	# include installation script
	if [ -e "install.sh" ]; then
		cp install.sh $PKG_DIR;
	fi
	
	# include README file
	if [ -e "README" ]; then
		cp README $PKG_DIR;
	fi
	
	# include INSTALL file
	if [ -e "INSTALL" ]; then
		cp INSTALL $PKG_DIR;
	fi
	
	# include RELNOTES file
	if [ -e "RELNOTES" ]; then
		cp RELNOTES $PKG_DIR;
	fi
	
	# pre-build kernel modules

	if [ -d kernel-modules ]; then
		cp -f -r -L kernel-modules $PKG_DIR
	fi

	echo "done"
	
	# create package info file
	# The install.sh script expects it as follows right now:
	#	DRV_NAME
	#	DRV_DESC
	#	DRV_ARCH
	#	Date Packaged
	#	DRV_MODULES
	#	DRV_VERSION
	#	DRV_BUILD_DESC

	echo "$DRV_NAME"       >> "$PKG_DIR/pkginfo"
	echo "$DRV_DESC"       >> "$PKG_DIR/pkginfo"
	echo "$DRV_ARCH"       >> "$PKG_DIR/pkginfo"
	date +%Y%m%d           >> "$PKG_DIR/pkginfo"
	echo "$DRV_MODULES"    >> "$PKG_DIR/pkginfo"
	echo "$DRV_VERSION"    >> "$PKG_DIR/pkginfo"
	echo "$DRV_BUILD_DESC" >> "$PKG_DIR/pkginfo"
	
	# create tarball
	echo -n "Creating tarball..."
	
	ARCHIVE="$DRV_PKG_NAME.tar.gz"
	tar -czf $ARCHIVE $PKG_DIR

	# Check automatic build
	if [ $2 ]; then
	echo "done"
	echo ""
	echo "Package has been created. Press ENTER to continue."
	read KEY
	fi
}

create_rpm() {

	#####################################################################
	# Creates a generic RPM package.
	#####################################################################

	echo ""
	echo "RPM creation not yet implemented."
	echo ""
	exit 127;
}

create_deb() {

	#####################################################################
	# Creates a Debian DEB package.
	#####################################################################

	echo ""
	echo "DEB creation not yet implemented."
	echo ""
	exit 127;
}

create_tgz() {

	#####################################################################
	# Creates a Slackware TGZ.
	#####################################################################

	echo ""
	echo "TGZ creation not yet implemented."
	echo ""
	exit 127;
}

create_rh7rpm() {

	#####################################################################
	# Creates a RedHat 7 specific RPM package.
	#####################################################################

	echo ""
	echo "RedHat 7 RPM creation not yet implemented."
	echo ""
	exit 127;
}

###########################################################
# MAIN SCRIPT STARTS HERE
###########################################################

# Check parameters
if [ ! -e "$CVS_DIR" ]; then
	echo "Syntax: dripkg [CVS directory]"
	echo "You have to specify a valid DRI CVS directory."
	exit 127;
fi

# Check automatic build
if [ ! $2 ]; then
# Print some info
print_logo
echo "This script will package up the DRI 2D/3D modules and the DRM kernel sources."
echo "You have the choice of different package formats."
echo ""
echo "You should have pointed this script to a DRI CVS directory with a tree that"
echo "has already been compiled. Notice that you should have NOT compiled the DRM"
echo "kernel modules."
echo ""
echo "Press ENTER to continue or CTRL-C to abort."
read KEY
fi

# Check automatic build
if [ ! $2 ]; then
# Create working directory
print_logo
echo "The script will now create a 'dripkg' subdirectory."
echo "If this directory already exists it will be deleted."
echo ""
echo "Press ENTER to continue or CTRL-C to abort."
read KEY
fi
rm -f -r $PKG_DIR
mkdir -p $PKG_DIR


# List available drivers and let user select a driver
if [ $2 ]; then
	DRV=$2;
else
unset KEY
unset I
until [ $KEY -ge 0 ] && [ $KEY -le $I ];
do
	print_logo
	echo "Select the driver you want to package:"
	echo ""
	
	I=1
	for DRV in ${DRIVERS[*]}
	do
		eval "echo \"	$I. $DRV - \$${DRV}_DESC\""
		let I=I+1
	done

	let I=I-2		# number of array elements
	echo ""
	echo -n "Selection: "
	read KEY
	let KEY=KEY-1		# zero based array index

done

# Determine driver info
DRV=${DRIVERS[$KEY]}
fi
eval "DRV_ID=\"\$${DRV}_ID\""
eval "DRV_NAME=\"\$${DRV}_NAME\""
eval "DRV_DESC=\"\$${DRV}_DESC\""
eval "DRV_CVS_DIR=\"\$${DRV}_CVS_DIR\""
eval "DRV_CVS_DRI=\"\$${DRV}_CVS_DRI\""
eval "DRV_MODULES=\"\$${DRV}_MODULES\""
eval "DRV_COMMAND=\"\$${DRV}_COMMAND\""

# Check automatic build
if [ ! $2 ]; then
# Allow user to enter a build description and tag
print_logo
echo "Here you can enter a specific driver version and build information."
echo ""
echo "This information is optional."
echo ""
echo -n "Driver Version    : "
read DRV_VERSION
echo -n "Build Description : "
read DRV_BUILD_DESC
echo -n "Build Tag         : "
read DRV_BUILD_TAG
fi

# Select driver architecture
if [ $3 ]; then
	DRV_ARCH=$3;
else
unset KEY
until [ "$KEY" == "1" ] || [ "$KEY" == "2" ] || [ "$KEY" == "3" ];
do
   print_logo
   echo "Please select the driver target architecture:"
   echo ""
   echo "	1. Intel x86"
   echo "	2. PowerPC"
   echo "	3. Alpha"
   echo ""
   echo -n "Selection: "
   read KEY;
done

if [ "$KEY" == "1" ]; then
	DRV_ARCH="i386";
elif [ "$KEY" == "2" ]; then
	DRV_ARCH="ppc";
elif [ "$KEY" == "3" ]; then
	DRV_ARCH="alpha";
fi
fi


# Let user select package format
if [ $4 ]; then
	FMT=$4;
else
unset KEY
unset I
until [ $KEY -ge 0 ] && [ $KEY -le $I ];
do
	print_logo
	echo "Select the desired package format:"
	echo ""
	
	I=1
	for FMT in ${FORMATS[*]}
	do
		eval "echo \"	$I. $FMT - \$${FMT}_DESC\""
		let I=I+1
	done

	let I=I-2		# number of array elements
	echo ""
	echo -n "Selection: "
	read KEY
	let KEY=KEY-1		# zero based array index

done

# Determine format info
FMT=${FORMATS[$KEY]}
fi

eval "DRV_PKG_TYPE=\"${FMT}\""
eval "DRV_PKG_FUNC=\"\$${FMT}_FUNC\""
eval "DRV_PKG_DESC=\"\$${FMT}_DESC\""

# Get package name
if [ X$5 != X ]; then
	DRV_PKG_NAME=$5
else
	if [ -n "$DRV_BUILD_TAG" ]; then
		DRV_PKG_NAME=$DRV_NAME"-"$DRV_BUILD_TAG"-"`date +%Y%m%d`"-"$DRV_ARCH"-"$OS_NAME;
	else
		DRV_PKG_NAME=$DRV_NAME"-"`date +%Y%m%d`"-"$DRV_ARCH"-"$OS_NAME;
	fi	
fi

# Check automatic build
if [ ! $2 ]; then
# Print info screen
print_logo
echo "You have entered the following: "
echo ""
echo "Driver            : $DRV_NAME"
echo "Description       : $DRV_DESC"
echo "Architecture      : $DRV_ARCH"
echo ""
echo "Version           : $DRV_VERSION"
echo "Build Description : $DRV_BUILD_DESC"
echo "Build Tag         : $DRV_BUILD_TAG"
echo ""
echo "Package Type      : $DRV_PKG_TYPE ($DRV_PKG_DESC)"
echo "Package Name      : $DRV_PKG_NAME"
echo ""
echo "Press ENTER to create package or CTRL-C to abort."
read KEY
fi

# Run package specific create function
$DRV_PKG_FUNC

# Print a goodbye message
print_logo
echo "Your package has been created."
echo ""
echo "Thank you for using the DRI Packaging Script."
echo ""

# NOTE:
# Add some FTP uploading code here or in create function later.
