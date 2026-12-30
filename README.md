# ksonthefly

Windows, Linux, WSL의 TeX Live에서, 컴파일 도중에 빠진 패키지를 `tlmgr`로 자동 설치하는 도구입니다.
작은 규모로 설치한 TeX Live를 위해 만들었습니다. 아직 시제품입니다.

## 대상과 특징

주 대상은 Windows입니다. Linux와 WSL의 TeX Live에는 비슷한 일을 하는 `texliveonfly`가 있습니다.

`texliveonfly`와 다른 점은, `MKTEXTEX=1`만 켜면 `lualatex` 같은 컴파일 명령을 그대로 실행해도 빠진 패키지가 설치된다는 것입니다. 새로 설치한 글꼴 때문에 컴파일이 실패하면 한 번 더 실행하거나 `ksonthefly` 명령을 쓰십시오. 장기적으로는 MiKTeX의 자동 설치(`mpm`)에 가까운 사용감을 목표로 합니다.

```sh
export MKTEXTEX=1          # Linux, WSL
set MKTEXTEX=1             # Windows cmd
$env:MKTEXTEX = "1"        # Windows PowerShell
```

## 동작 방식

- kpathsea는 파일을 찾지 못하면 `mktextex`을 호출합니다. TeX Live에 없는 이 프로그램을 ksonthefly가 제공합니다.
- `mktextex`은 색인에서 패키지를 찾아 `tlmgr install`을 실행합니다. `.sty` 같은 파일은 설치 후 컴파일이 그대로 이어집니다.
- 새로 설치한 글꼴은 실행 중인 엔진이 보지 못할 수 있습니다. 그래서 `ksonthefly` 명령은 설치가 있었던 컴파일이 실패하면 다시 실행합니다.

## 설치

### Windows

저장소 전체를 내려받아, 그 폴더에서 실행합니다. TeX Live 폴더에 쓸 수 있는 권한이 필요합니다.

```bat
.\setup-ksonthefly.bat
```

TeX Live 위치는 `PATH`에 있는 `kpsewhich`로 자동 확인하고 화면에 표시합니다. `PATH`에 없거나 다른 TeX Live에 설치하려면 먼저 지정합니다.

```bat
set TLROOT=c:\texlive\2026
```

PowerShell에서는 `$env:TLROOT = "c:\texlive\2026"`입니다.

제거할 때는 다음과 같이 합니다. 설치된 패키지와 색인은 남습니다.

```bat
.\setup-ksonthefly.bat remove
```

### Linux, WSL

[tug.org에서 설치한 TeX Live](https://tug.org/texlive/)가 필요합니다. `apt`나 `dnf`로 설치한 TeX Live는 `tlmgr`로 패키지를 설치할 수 없어 지원하지 않습니다.

```sh
sh setup-ksonthefly.sh
sh setup-ksonthefly.sh remove   # 제거
```

컴파일하는 사용자가 TeX Live 폴더에 쓸 수 있어야 합니다. `sudo`로 실행하지 마십시오. WSL에서는 Windows의 TeX Live와 별개로 WSL 안에 설치한 TeX Live에 적용됩니다.

`xelatex`에서 글꼴 이름으로 TeX Live의 글꼴을 쓰려면 fontconfig 설정이 따로 필요합니다.

### TeX Live 배포본에 직접 넣기 (Windows)

| 저장소의 파일 | 넣을 위치 |
|---|---|
| `scripts\ksonthefly\` 안의 파일 모두 | `texmf-dist\scripts\ksonthefly\` |
| `bin\windows\ksonthefly.bat` | `bin\windows\` |
| (`bin\windows\runscript.exe`의 복사본) | `bin\windows\mktextex.exe` |

파일을 넣은 뒤 `mktexlsr`를 실행합니다. 패키지 색인은 사용자가 `ksonthefly`를 처음 실행할 때 만들어집니다.

## 사용

```bat
ksonthefly pdflatex document.tex
ksonthefly xelatex document.tex
ksonthefly lualatex -output-directory=out document.tex
```

- 엔진은 `-halt-on-error -interaction=nonstopmode`로 실행됩니다.
- 화면의 점(`.`)은 파일이나 글꼴을 확인하고 있다는 표시입니다.
- 상호참조를 위한 반복 컴파일은 하지 않습니다.
- 설치 기록은 `TEXMFVAR` 아래 `mktextex\tlmgr.log`에 남습니다. 위치는 `kpsewhich -var-value TEXMFVAR`로 확인합니다.

| 환경변수 | 효과 |
|---|---|
| `KSONTHEFLY_VERBOSE=1` | kpathsea의 호출 메시지까지 모두 표시 |
| `MKTEXTEX_DRYRUN=1` | 설치하지 않고 필요한 패키지 이름만 표시 |

`ksonthefly` 없이 엔진을 직접 실행하려면 `MKTEXTEX=1`을 설정합니다. 이 경우 다시 컴파일하는 것은 직접 해야 합니다.

## 색인 갱신

패키지 색인은 가끔 다시 만듭니다.

```bat
mktextex --update-index
```

글꼴 이름 색인 `fontnames.tsv`는 저장소에 들어 있습니다. TeX Live가 새로 나오면 **full 설치본**에서 다시 만듭니다.

```bat
texlua make-fontindex.tlu fontnames.tsv
```

## 한계

- 다루는 파일은 `.sty`, `.cls`, `.def`, `.clo`, `.fd`, `.ldf`와 fontspec으로 선언한 OpenType/TrueType 글꼴입니다.
- 한글 글꼴 이름(`나눔명조` 등)은 처리하지 못합니다. `Nanum Myeongjo`처럼 영문 이름을 씁니다.
- `\font`로 직접 선언한 글꼴은 처리하지 못합니다.
- 시스템에 이미 있는 글꼴이라도 TeX Live에 같은 이름의 글꼴이 있고 그 패키지가 없으면 설치합니다.
- `latexmk`와 함께 쓰는 것은 시험하지 않았습니다.

## 라이선스

MIT 라이선스입니다. [LICENSE](LICENSE)를 보십시오.
