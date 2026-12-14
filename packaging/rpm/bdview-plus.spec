# RPM package of BDView+ for UltramarineOS / Fedora.
# Build it with packaging/build-rpm.sh, which creates the two source archives.

# The release profile strips the executable, so there is nothing to put in a debuginfo package.
%global debug_package %{nil}

Name:           bdview-plus
Version:        %{?pkg_version}%{!?pkg_version:1.0.3}
Release:        1%{?dist}
Summary:        Blu-ray and Ultra HD disc analyzer

License:        LGPL-2.1-or-later
URL:            https://github.com/ObsidianRiftStudios/BDView-Plus
Source0:        %{name}-%{version}.tar.gz
Source1:        %{name}-%{version}-vendor.tar.gz

BuildRequires:  cargo
BuildRequires:  rust
BuildRequires:  gcc
BuildRequires:  desktop-file-utils
BuildRequires:  ImageMagick

# The window system and OpenGL libraries are loaded at run time, so RPM cannot find them by itself.
Requires:       libglvnd-glx%{?_isa}
Requires:       libglvnd-egl%{?_isa}
Requires:       libxkbcommon%{?_isa}
Requires:       libxkbcommon-x11%{?_isa}
Requires:       libX11%{?_isa}
Requires:       libX11-xcb%{?_isa}
Requires:       libXcursor%{?_isa}
Requires:       libXi%{?_isa}
Requires:       libXrandr%{?_isa}
Requires:       libwayland-client%{?_isa}
Requires:       libwayland-cursor%{?_isa}
Requires:       libwayland-egl%{?_isa}
Requires:       hicolor-icon-theme

# Disc decryption, the preview, the file dialogs and the update check.
Recommends:     libbluray%{?_isa}
Recommends:     mpv-libs%{?_isa}
Recommends:     xdg-desktop-portal
Recommends:     curl

Conflicts:      tuxinfo

%description
BDView+ shows the playlists, streams and measured bit rates of a Blu-ray or
UHD disc (drive, folder or ISO image), with bit rate charts, a report, and a
video preview. Based on BDInfo.

Disc decryption and the preview use libbluray and libmpv when they are
installed (libmmbd from MakeMKV can be used for protected discs).

%prep
%autosetup -n %{name}-%{version} -a 1
mkdir -p .cargo
cat > .cargo/config.toml <<'EOF'
[source.crates-io]
replace-with = "vendored-sources"

[source.vendored-sources]
directory = "vendor"
EOF

%build
cargo build --release --offline --locked
# Licenses of the Rust crates built into the executable.
cargo tree --offline --locked --edges normal --target "$(rustc -vV | sed -n 's/^host: //p')" \
    --prefix none --format '{p}: {l}' | sed 's/ (\*)$//; s/ (.*):/:/' | sort -u > LICENSE.dependencies

%check
# saved_scan_reports_the_same needs sample discs that only exist on a developer machine.
cargo test --release --offline --locked -- --skip saved_scan_reports_the_same
desktop-file-validate %{buildroot}%{_datadir}/applications/%{name}.desktop

%install
install -Dpm 755 target/release/%{name} %{buildroot}%{_bindir}/%{name}
packaging/make-icons.sh %{buildroot}%{_datadir}/icons/hicolor
mkdir -p %{buildroot}%{_datadir}/applications
sed 's|@BIN@|%{name}|' packaging/%{name}.desktop > %{buildroot}%{_datadir}/applications/%{name}.desktop

%files
%license LICENSE LICENSE.dependencies
%doc README.md
%{_bindir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png

%changelog
* Sun Dec 13 2026 Obsidian Rift Studios <support@obsidianrift.net> - 1.0.3-1
- Load libbluray.so.4, as shipped by Arch Linux

* Sun Dec 13 2026 Obsidian Rift Studios <support@obsidianrift.net> - 1.0.2-1
- New logo

* Sun Dec 13 2026 Obsidian Rift Studios <support@obsidianrift.net> - 1.0.1-1
- Load libbluray.so.3, as shipped by Fedora 44 and 45

* Sun Dec 13 2026 Obsidian Rift Studios <support@obsidianrift.net> - 1.0.0-1
- First RPM release for UltramarineOS and Fedora
