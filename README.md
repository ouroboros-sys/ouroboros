## ouroboros

hobby operating system, with a microkernel.

> quite far from done, dont expect anything crazy :)

### build

ouroboros uses [jinx](https://github.com/Mintsuki/Jinx) as the distro build tool, so get the depenencies of that first.

then run something like:
```bash
mkdir build-x86_64 && cd build-x86_64
../build-support/makeiso.sh
```
for an iso, see [jinx](https://github.com/Mintsuki/Jinx) for more info.

### license

MPL-2.0, see [COPYING.txt](./COPYING.txt) for more info.