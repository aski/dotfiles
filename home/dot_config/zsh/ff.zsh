ff() {
flatpak run \
  --sandbox \
  --disallow=devel \
  --share=network \
  --socket=wayland \
  --socket=pulseaudio \
  --device=dri \
  --env=MOZ_ENABLE_WAYLAND=1 \
  --command=sh \
  org.mozilla.firefox -c '
    mkdir -p /tmp/ff-profile &&
    cat << "EOF" > /tmp/ff-profile/user.js
user_pref("media.navigator.enabled", false);
user_pref("privacy.resistFingerprinting", true);
user_pref("privacy.resistFingerprinting.letterboxing", true);
user_pref("geo.enabled", false);
EOF
    exec firefox --no-remote --profile /tmp/ff-profile "$@"
  ' -- "$@" >/dev/null 2>&1 & disown
}

