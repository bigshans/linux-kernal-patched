# Maintainer: Joan Figueras <ffigue at gmail dot com>
# Contributor: Torge Matthies <openglfreak at googlemail dot com>
# Contributor: Jan Alexander Steffens (heftig) <heftig@archlinux.org>
# Contributor: Yoshi2889 <rick.2889 at gmail dot com>
# Contributor: Tobias Powalowski <tpowa@archlinux.org>
# Contributor: Thomas Baechler <thomas@archlinux.org>

##
## The following variables can be customized at build time. Use env or export to change at your wish
##
##   Example: env _microarchitecture=98 use_numa=n use_tracers=n makepkg -sc
##
## Look inside 'choose-gcc-optimization.sh' to choose your microarchitecture
## Valid numbers between: 0 to 99
## Default is: 0 => generic
## Good option if your package is for one machine: 98 (Intel native) or 99 (AMD native)
if [ -z ${_microarchitecture+x} ]; then
  _microarchitecture=0
fi

# Android / binder support is applied via scripts/config in prepare().

# _compiler=clang

## Disable NUMA since most users do not have multiple processors. Breaks CUDA/NvEnc.
## Archlinux and Xanmod enable it by default.
## Set variable "use_numa" to: n to disable (possibly increase performance)
##                             y to enable  (stock default)
if [ -z ${use_numa+x} ]; then
  use_numa=y
fi

## For performance you can disable FUNCTION_TRACER/GRAPH_TRACER. Limits debugging and analyzing of the kernel.
## Stock Archlinux and Xanmod have this enabled. 
## Set variable "use_tracers" to: n to disable (possibly increase performance)
##                                y to enable  (stock default)
if [ -z ${use_tracers+x} ]; then
  use_tracers=n
fi

## Choose between GCC and CLANG config (default is GCC)
## Use the environment variable "_compiler=clang"
if [ "${_compiler:-gcc}" = "clang" ]; then
  _compiler_flags="CC=clang HOSTCC=clang LLVM=1 LLVM_IAS=1"
fi

# Choose between the 4 main configs for stable branch. Default x86-64-v1 which use CONFIG_GENERIC_CPU2:
# Possible values: config_x86-64-v1 (default) / config_x86-64-v2 / config_x86-64-v3 / config_x86-64-v4
# This will be overwritten by selecting any option in microarchitecture script
# Source files: https://github.com/xanmod/linux/tree/5.17/CONFIGS/xanmod/gcc
if [ -z ${_config+x} ]; then
  _config=config
fi

# Compress modules with ZSTD (to save disk space)
if [ -z ${_compress_modules+x} ]; then
  _compress_modules=y
fi

## BORE's base CPU slice lower bound (ns).
## With HZ=1000 the effective base slice is DIV_ROUNDUP(value, 1ms) * 1ms:
##   1000000 -> 1ms (lower latency), 2000000 -> 2ms (balanced, BORE default),
##   3000000..4000000 -> thicker slices (more throughput, less responsiveness)
if [ -z ${_min_base_slice_ns+x} ]; then
  _min_base_slice_ns=2000000
fi

## Transparent Huge Pages sysfs default: always / madvise / never
## madvise = 只对显式标记(MADV_HUGEPAGE)的内存用大页，RSS 更友好（默认）
## always  = 内核自动对所有匿名内存用大页，偏性能但内存占用更大
## never   = 完全不用大页（7.3+ 支持）
if [ -z ${_thp+x} ]; then
  _thp=madvise
fi

# Compile ONLY used modules to VASTLY reduce the number of modules built
# and the build time.
#
# To keep track of which modules are needed for your specific system/hardware,
# give module_db script a try: https://aur.archlinux.org/packages/modprobed-db
# This PKGBUILD read the database kept if it exists
#
# More at this wiki page ---> https://wiki.archlinux.org/index.php/Modprobed-db
if [ -z ${_localmodcfg} ]; then
  _localmodcfg=n
fi

# Tweak kernel options prior to a build via nconfig
if [ -z ${_makenconfig} ]; then
  _makenconfig=n
fi

### IMPORTANT: Do no edit below this line unless you know what you're doing

pkgbase=linux-xanmod-bore-cjktty
_major=7.3
pkgver=${_major}.10
_branch="${_major%%.*}.x"
xanmod=1
# _sf_branch=edge
_sf_branch=main
# cjktty patch version is independent of the kernel/XanMod version; bump it
# separately when upstream bigshans/cjktty-patches publishes a new patch.
_cjk_ver=7.3.5
# CJK 32x32 font data patch (upstream bigshans/cjktty-patches, not versioned
# alongside the kernel). Pinned to the last commit touching the file so the
# 44 MiB download is reproducible.
_cjk_font_commit=b43d618da6d6536338761a5fc7c9c377c318fb9e
# BORE scheduler patch (upstream firelzrd). Versioned on purpose: stale copies
# are never silently reused across kernel or BORE bumps.
_bore_ver=7.0.1
_bore_commit=715ea6fe8192ada3a0de6deb7015571bc638b5cc
pkgrel=${xanmod}
pkgdesc='Linux Xanmod'
url="http://www.xanmod.org/"
arch=(x86_64)

license=(GPL2)
makedepends=(
  bc
  cpio
  gettext
  libelf
  pahole
  perl
  python
  tar
  xz
  zstd
)
if [ "${_compiler:-gcc}" = "clang" ]; then
  makedepends+=(clang llvm lld)
fi
options=('!strip' '!debug' '!lto')
source=("https://cdn.kernel.org/pub/linux/kernel/v${_branch}/linux-${_major}.tar."{xz,sign}
        "patch-${pkgver}-xanmod${xanmod}.xz::https://downloads.sourceforge.net/project/xanmod/releases/${_sf_branch}/${pkgver}-xanmod${xanmod}/patch-${pkgver}-xanmod${xanmod}.xz"
        "https://raw.githubusercontent.com/bigshans/cjktty-patches/master/v${_branch}/cjktty-${_cjk_ver}.patch"
        "cjktty-add-cjk32x32-font-data.patch::https://raw.githubusercontent.com/bigshans/cjktty-patches/${_cjk_font_commit}/cjktty-add-cjk32x32-font-data.patch"
        "0001-bore-${pkgver}-${_bore_ver}.patch::https://raw.githubusercontent.com/firelzrd/bore-scheduler/${_bore_commit}/patches/testing/0001-linux7.3-rc2-bore-${_bore_ver}.patch"
        choose-gcc-optimization.sh)

validpgpkeys=(
    'ABAF11C65A2970B130ABE3C479BE3E4300411886' # Linux Torvalds
    '647F28654894E3BD457199BE38DBBDC86092693E' # Greg Kroah-Hartman
)

sha256sums=('87363c24f10e06321eb362765521094e94471f6bff8bce2d6b3e40f39f004953'
            'SKIP'
            'a671e372a81bb3fa6e527c354fa9723f8f677a8b43370962ef4ee970ddccd09d'
            '49174ddbd1a80d19593240c2b782b8d5ce028c37a4f445ce40230fcba3f57680'
            'c648ff21f0a5714743bbae85d6c6e1ed2bf961b6bca976d4c6b4c8d3f6b2739f'
            '59349771e5cde001b5456b29b9d302f5dca9cdbe60beb43d1161a85b21c1a82d'
            '1ac18cad2578df4a70f9346f7c6fccbb62f042a0ee0594817fdef9f2704904ee')

export KBUILD_BUILD_HOST=${KBUILD_BUILD_HOST:-archlinux}
export KBUILD_BUILD_USER=${KBUILD_BUILD_USER:-makepkg}
export KBUILD_BUILD_TIMESTAMP=${KBUILD_BUILD_TIMESTAMP:-$(date -Ru${SOURCE_DATE_EPOCH:+d @$SOURCE_DATE_EPOCH})}

prepare() {
  cd linux-${_major}

  # Apply Xanmod patch
  patch -Np1 --no-backup-if-mismatch -i ../patch-${pkgver}-xanmod${xanmod}

  msg2 "Setting version..."
  echo "-$pkgrel" > localversion.10-pkgrel
  echo "${pkgbase#linux-xanmod}" > localversion.20-pkgname

  # Apply remaining patches (cjktty CJK console + BORE scheduler)
  local src patch_path
  for src in "${source[@]}"; do
    src="${src%%::*}"
    src="${src##*/}"
    [[ $src = *.patch ]] || continue
    patch_path="../$src"
    if [[ $src == *bore* ]]; then
      # XanMod already sets sysctl_sched_tunable_scaling to SCHED_TUNABLESCALING_NONE,
      # while the pristine upstream BORE patch expects the upstream LOG default in its
      # context. Restore that line so the upstream patch applies cleanly; the patch's
      # #ifdef CONFIG_SCHED_BORE then selects NONE again for BORE builds.
      sed -i 's/^\(unsigned int sysctl_sched_tunable_scaling = \)SCHED_TUNABLESCALING_NONE;/\1SCHED_TUNABLESCALING_LOG;/' kernel/sched/fair.c

      # XanMod 7.3.10 backported the upstream EEVDF fix that renames
      # requeue_delayed_entity() to requeue_delayed_task() and drops the second
      # (late) delayed-task requeue in enqueue_task_fair(). The upstream BORE
      # patch is still generated against vanilla 7.3, so those hunks conflict
      # (and the middle hunk gets fuzz-applied with an undefined `flags`).
      # Rebase the patch on the fly in a temp copy: rename the identifier and
      # drop the hunk touching the now-removed `if (se->on_rq && se->sched_delayed)`.
      if grep -q 'requeue_delayed_task(' kernel/sched/fair.c; then
        patch_path=$(mktemp)
        awk '
          function flush() {
            if (buf != "") { if (!drop) printf "%s", buf; buf = ""; drop = 0; inhunk = 0 }
          }
          /^@@ / {
            flush(); inhunk = 1
            line = $0; gsub(/requeue_delayed_entity/, "requeue_delayed_task", line)
            buf = line ORS; next
          }
          /^diff --git / { flush(); print; next }
          {
            if (inhunk) {
              line = $0; gsub(/requeue_delayed_entity/, "requeue_delayed_task", line)
              if (line ~ /if \(se->on_rq && se->sched_delayed\)/) drop = 1
              buf = buf line ORS
            } else print
          }
          END { flush() }
        ' "../$src" > "$patch_path"
      fi
    fi
    msg2 "Applying patch $src..."
    patch -Np1 --no-backup-if-mismatch < "$patch_path"
    [[ $patch_path == ../* ]] || rm -f "$patch_path"
    msg2 "$src patched"
  done

  # Applying configuration
  cp -vf CONFIGS/x86_64/${_config} .config
  # enable LTO_CLANG_THIN
  if [ "${_compiler:-gcc}" = "clang" ]; then
    scripts/config --disable LTO_CLANG_FULL
    scripts/config --enable LTO_CLANG_THIN
    _LLVM=1
  fi

  # Setting features for desktop use
  msg2 "Setting features for desktop use..."
  scripts/config --set-val CONFIG_BLK_DEV_LOOP_MIN_COUNT 0 \
                 --enable SCHED_BORE

  # CJK console fonts (16x16 has the highest preference, so it is picked by
  # default). The 32x32 glyph data is used automatically once the console runs
  # a 16x32 primary font, e.g. boot with fbcon=font:TER16x32 or run
  # `setfont ter-16x32`. CONFIG_FONT_TER16x32 is already enabled by XanMod.
  scripts/config --enable CONFIG_FONT_CJK_16x16 \
                 --enable CONFIG_FONT_CJK_32x32

  # Change tick rate to 1000.
  scripts/config -d HZ_500
  scripts/config -e HZ_1000
  scripts/config --set-val HZ 1000

  # Transparent Huge Pages policy (see _thp at the top)
  case "$_thp" in
    always)
      scripts/config --disable CONFIG_TRANSPARENT_HUGEPAGE_MADVISE \
                     --enable  CONFIG_TRANSPARENT_HUGEPAGE_ALWAYS ;;
    madvise)
      scripts/config --disable CONFIG_TRANSPARENT_HUGEPAGE_ALWAYS \
                     --enable  CONFIG_TRANSPARENT_HUGEPAGE_MADVISE ;;
    never)
      scripts/config --disable CONFIG_TRANSPARENT_HUGEPAGE_ALWAYS \
                     --disable CONFIG_TRANSPARENT_HUGEPAGE_MADVISE \
                     --enable  CONFIG_TRANSPARENT_HUGEPAGE_NEVER ;;
    *)
      error "Invalid _thp='%s' (expected: always, madvise, never)" "$_thp"
      exit 1 ;;
  esac

  # BORE base slice lower bound (see _min_base_slice_ns at the top)
  scripts/config --set-val MIN_BASE_SLICE_NS ${_min_base_slice_ns}

  # Enable full tickless mode
  scripts/config -d HZ_PERIODIC
  scripts/config -d NO_HZ_IDLE
  scripts/config -d CONTEXT_TRACKING_USER_FORCE
  scripts/config -e NO_HZ_FULL
  scripts/config -e NO_HZ
  scripts/config -e NO_HZ_COMMON
  scripts/config -e CONTEXT_TRACKING

  # set RCU
  scripts/config -e RT_MUTEXES
  scripts/config -e PREEMPT_RCU
  scripts/config -e RCU_EXPERT
  scripts/config -d FORCE_TASKS_RCU
  scripts/config -d FORCE_TASKS_RUDE_RCU
  scripts/config -d FORCE_TASKS_TRACE_RCU
  scripts/config --set-val RCU_FANOUT 32
  scripts/config --set-val RCU_FANOUT_LEAF 16
  scripts/config -e RCU_BOOST
  scripts/config --set-val RCU_BOOST_DELAY 500
  scripts/config -d RCU_EXP_KTHREAD
  scripts/config -e RCU_NOCB_CPU
  scripts/config -e RCU_NOCB_CPU_DEFAULT_ALL
  scripts/config -d RCU_NOCB_CPU_CB_BOOST
  scripts/config -d TASKS_TRACE_RCU_READ_MB
  scripts/config -e RCU_LAZY

  # Enable full preempt.
  scripts/config -e PREEMPT_BUILD
  scripts/config -d PREEMPT_NONE
  scripts/config -d PREEMPT_VOLUNTARY
  scripts/config -d PREEMPT_LAZY
  scripts/config -e PREEMPT
  scripts/config -e PREEMPT_COUNT
  scripts/config -e PREEMPTION
  scripts/config -e PREEMPT_DYNAMIC

  # CONFIG_STACK_VALIDATION gives better stack traces. Also is enabled in all official kernel packages by Archlinux team
  scripts/config --enable CONFIG_STACK_VALIDATION

  # Enable IKCONFIG following Arch's philosophy
  scripts/config --enable CONFIG_IKCONFIG \
                 --enable CONFIG_IKCONFIG_PROC

  # Trim things that only add size / build time on a desktop build
  scripts/config --disable CONFIG_KALLSYMS_ALL \
                 --disable CONFIG_MODULE_SIG_ALL

  # Prefer zstd for zswap (better speed/ratio trade-off than the default lzo)
  scripts/config --disable CONFIG_ZSWAP_COMPRESSOR_DEFAULT_LZO \
                 --enable  CONFIG_ZSWAP_COMPRESSOR_DEFAULT_ZSTD

  scripts/config --module  CONFIG_ASHMEM
  scripts/config --enable  CONFIG_ANDROID
  scripts/config --set-str CONFIG_ANDROID_BINDER_DEVICES ""
  # Requested by Alexandre Frade to fix issues in python-gbinder
  scripts/config --enable CONFIG_ANDROID_BINDERFS
  scripts/config --enable CONFIG_ANDROID_BINDER_IPC

  # User set. See at the top of this file
  if [ "$use_tracers" = "y" ]; then
    msg2 "Enabling CONFIG_FTRACE only if we are not compiling with clang..."
    if [ "${_compiler:-gcc}" = "gcc" ]; then
      scripts/config --enable CONFIG_FTRACE \
                     --enable CONFIG_FUNCTION_TRACER \
                     --enable CONFIG_STACK_TRACER
    fi
  else
    msg2 "Disabling CONFIG_FTRACE / FUNCTION_TRACER / STACK_TRACER..."
    scripts/config --disable CONFIG_FTRACE \
                   --disable CONFIG_FUNCTION_TRACER \
                   --disable CONFIG_STACK_TRACER
  fi

  if [ "$use_numa" = "n" ]; then
    msg2 "Disabling NUMA..."
    scripts/config --disable CONFIG_NUMA
  fi

  # Compress modules by default (following Arch's kernel)
  if [ "$_compress_modules" = "y" ]; then
    scripts/config --enable CONFIG_MODULE_COMPRESS \
                   --enable CONFIG_MODULE_COMPRESS_ZSTD
  fi

  ## Use Arch Wiki TOMOYO configuration: https://wiki.archlinux.org/title/TOMOYO_Linux#Installation_2
  msg2 "Replacing Debian TOMOYO configuration with upstream Arch Linux..."
  scripts/config --set-str CONFIG_SECURITY_TOMOYO_POLICY_LOADER      "/usr/bin/tomoyo-init"
  scripts/config --set-str CONFIG_SECURITY_TOMOYO_ACTIVATION_TRIGGER "/usr/lib/systemd/systemd"

  # Let's user choose microarchitecture optimization in GCC
  # Use default microarchitecture only if we have not choosen another microarchitecture
  if [ "$_microarchitecture" -ne "0" ]; then
    ../choose-gcc-optimization.sh $_microarchitecture
  fi

  # This is intended for the people that want to build this package with their own config
  # Put the file "myconfig" at the package folder (this will take preference) or "${XDG_CONFIG_HOME}/linux-xanmod/myconfig"
  # If we detect partial file with scripts/config commands, we execute as a script
  # If not, it's a full config, will be replaced
  for _myconfig in "${SRCDEST}/myconfig" "${HOME}/.config/linux-xanmod/myconfig" "${XDG_CONFIG_HOME}/linux-xanmod/myconfig" ; do
    if [ -f "${_myconfig}" ] && [ "$(wc -l <"${_myconfig}")" -gt "0" ]; then
      if grep -q 'scripts/config' "${_myconfig}"; then
        # myconfig is a partial file. Executing as a script
        msg2 "Applying myconfig..."
        bash -x "${_myconfig}"
      else
        # myconfig is a full config file. Replacing default .config
        msg2 "Using user CUSTOM config..."
        cp -f "${_myconfig}" .config
      fi
      echo
      break
    fi
  done

  ### Optionally load needed modules for the make localmodconfig
  # See https://aur.archlinux.org/packages/modprobed-db
  if [ "$_localmodcfg" = "y" ]; then
    if [ -f $HOME/.config/modprobed.db ]; then
      msg2 "Running Steven Rostedt's make localmodconfig now"
      make ${_compiler_flags} LSMOD=$HOME/.config/modprobed.db localmodconfig
    else
      msg2 "No modprobed.db data found"
      exit 1
    fi
  fi

  msg2 "make ${_compiler_flags} olddefconfig"
  make ${_compiler_flags} olddefconfig
  #diff -u CONFIGS/xanmod/gcc/${_config} .config || :

  make -s kernelrelease > version
  msg2 "Prepared %s version %s" "$pkgbase" "$(<version)"

  if [ "$_makenconfig" = "y" ]; then
    make ${_compiler_flags} nconfig
  fi

  # save configuration for later reuse
  cat .config > "${SRCDEST}/config.last"
}

build() {
  cd linux-${_major}

  # makepkg 会导出发行版硬化用的 CFLAGS（含 -Werror=format-security），它们会
  # 漏进 kernel 的 tools/ 用户态构建。bpftool 的 bootstrap 会用
  #   $(filter-out -W -Wall -Wextra -Wformat%,...)
  # 过滤 HOST_CFLAGS，把配对的 -Wformat 一并删掉，只剩 -Werror=format-security，
  # 于是 tools/lib/bpf 解析阶段探测 LP64 时（make 的 $(shell $(CC) $(CFLAGS) -E)）
  # 会报：cc1: error: '-Wformat-security' ignored without '-Wformat'
  # 内核 kbuild 本身不使用环境变量 CFLAGS，这里直接丢弃，让 tools/ 用上游默认值。
  unset CFLAGS CXXFLAGS

  make ${_compiler_flags} all -j"$(nproc)"
  make -C tools/bpf/bpftool vmlinux.h feature-clang-bpf-co-re=1
}

_package() {
  pkgdesc="The Linux kernel and modules with Xanmod patches"
  depends=(coreutils kmod initramfs)
  optdepends=('crda: to set the correct wireless channels of your country'
              'linux-firmware: firmware images needed for some devices')
  provides=(VIRTUALBOX-GUEST-MODULES
            WIREGUARD-MODULE
            KSMBD-MODULE
            NTFS3-MODULE)
  replaces=(
    virtualbox-guest-modules-arch
    wireguard-arch
  )

  cd linux-${_major}
  local modulesdir="$pkgdir/usr/lib/modules/$(<version)"

  msg2 "Installing boot image..."
  # systemd expects to find the kernel here to allow hibernation
  # https://github.com/systemd/systemd/commit/edda44605f06a41fb86b7ab8128dcf99161d2344
  install -Dm644 "$(make -s image_name)" "$modulesdir/vmlinuz"

  # Used by mkinitcpio to name the kernel
  echo "$pkgbase" | install -Dm644 /dev/stdin "$modulesdir/pkgbase"

  msg2 "Installing modules..."
  make INSTALL_MOD_PATH="$pkgdir/usr" INSTALL_MOD_STRIP=1 \
    DEPMOD=/doesnt/exist ZSTD="zstd -19" modules_install  # Suppress depmod

  rm "$modulesdir"/build
}

_package-headers() {
  pkgdesc="Headers and scripts for building modules for the $pkgdesc kernel"
  depends=(pahole)

  cd linux-${_major}
  local builddir="$pkgdir/usr/lib/modules/$(<version)/build"

  msg2 "Installing build files..."
  install -Dt "$builddir" -m644 .config Makefile Module.symvers System.map \
    localversion.* version vmlinux tools/bpf/bpftool/vmlinux.h
  install -Dt "$builddir/kernel" -m644 kernel/Makefile
  install -Dt "$builddir/arch/x86" -m644 arch/x86/Makefile
  cp -t "$builddir" -a scripts

  # add objtool for external module building and enabled VALIDATION_STACK option
  install -Dt "$builddir/tools/objtool" tools/objtool/objtool

  # required when DEBUG_INFO_BTF_MODULES is enabled
  install -Dt "$builddir/tools/bpf/resolve_btfids" tools/bpf/resolve_btfids/resolve_btfids

  msg2 "Installing headers..."
  cp -t "$builddir" -a include
  cp -t "$builddir/arch/x86" -a arch/x86/include
  install -Dt "$builddir/arch/x86/kernel" -m644 arch/x86/kernel/asm-offsets.s

  install -Dt "$builddir/drivers/md" -m644 drivers/md/*.h
  install -Dt "$builddir/net/mac80211" -m644 net/mac80211/*.h

  # http://bugs.archlinux.org/task/13146
  install -Dt "$builddir/drivers/media/i2c" -m644 drivers/media/i2c/msp3400-driver.h

  # http://bugs.archlinux.org/task/20402
  install -Dt "$builddir/drivers/media/usb/dvb-usb" -m644 drivers/media/usb/dvb-usb/*.h
  install -Dt "$builddir/drivers/media/dvb-frontends" -m644 drivers/media/dvb-frontends/*.h
  install -Dt "$builddir/drivers/media/tuners" -m644 drivers/media/tuners/*.h

  # https://bugs.archlinux.org/task/71392
  install -Dt "$builddir/drivers/iio/common/hid-sensors" -m644 drivers/iio/common/hid-sensors/*.h

  msg2 "Installing KConfig files..."
  find . -name 'Kconfig*' -exec install -Dm644 {} "$builddir/{}" \;

  msg2 "Removing unneeded architectures..."
  local arch
  for arch in "$builddir"/arch/*/; do
    [[ $arch = */x86/ ]] && continue
    echo "Removing $(basename "$arch")"
    rm -r "$arch"
  done

  msg2 "Removing documentation..."
  rm -r "$builddir/Documentation"

  msg2 "Removing broken symlinks..."
  find -L "$builddir" -type l -printf 'Removing %P\n' -delete

  msg2 "Removing loose objects..."
  find "$builddir" -type f -name '*.o' -printf 'Removing %P\n' -delete

  msg2 "Stripping build tools..."
  local file
  while read -rd '' file; do
    case "$(file -Sib "$file")" in
      application/x-sharedlib\;*)      # Libraries (.so)
        strip -v $STRIP_SHARED "$file" ;;
      application/x-archive\;*)        # Libraries (.a)
        strip -v $STRIP_STATIC "$file" ;;
      application/x-executable\;*)     # Binaries
        strip -v $STRIP_BINARIES "$file" ;;
      application/x-pie-executable\;*) # Relocatable binaries
        strip -v $STRIP_SHARED "$file" ;;
    esac
  done < <(find "$builddir" -type f -perm -u+x ! -name vmlinux -print0)

  msg2 "Stripping vmlinux..."
  strip -v $STRIP_STATIC "$builddir/vmlinux"
  msg2 "Adding symlink..."
  mkdir -p "$pkgdir/usr/src"
  ln -sr "$builddir" "$pkgdir/usr/src/$pkgbase"
}

pkgname=("${pkgbase}" "${pkgbase}-headers")
for _p in "${pkgname[@]}"; do
  eval "package_$_p() {
    $(declare -f "_package${_p#$pkgbase}")
    _package${_p#$pkgbase}
  }"
done

# vim:set ts=8 sts=2 sw=2 et:

