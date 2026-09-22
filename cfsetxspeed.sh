set -eu

probe_executable="$1"
template_copy="$2"
nm="$3"

# POSIX sed does not have "-i" so we define the following helper.

substitute () {
  sed -e "$1" "$template_copy" > "$template_copy.tmp"
  mv -f "$template_copy.tmp" "$template_copy"
}

# The "-P" guarantees that nm output will be in an appropriate format.

undefined_symbols=$("$nm" -P -u "$probe_executable")

for l in i o; do
  symbol="cfset${l}speed"

  # We search for the versioned symbol in nm's output. With GNU grep, we could
  # use "--only-matching" but POSIX grep does not have the option at all, even
  # the short "-o" form. So we use POSIX sed with "-n".
  versioned_symbol=$(printf '%s\n' "$undefined_symbols" \
                       | sed -n -e "s/^\(_\{0,1\}${symbol}@[^[:space:]]*\).*\$/\1/p" \
                       | head -n 1)

  if [ -n "$versioned_symbol" ]; then
    substitute "s/VERSIONING_PLACEHOLDER/VERSIONED/"
    substitute "s/${symbol}@SYMBOL_VERSION/${versioned_symbol}/"

    # We check that we don't get one versioned symbol and one unversioned one,
    # just in case.

    if [ "${versioning+x}" = "x" ] && [ "$versioning" != "versioned" ]; then
      echo "cfsetxspeed.sh: inconsistent versioning" >&2
      exit 1
    else
      versioning="versioned"
    fi

  elif printf '%s\n' "$undefined_symbols" | grep -q "^_\{0,1\}${symbol}[[:space:]]"; then
    # We have a symbol without a version suffix

    substitute "s/VERSIONING_PLACEHOLDER/UNVERSIONED/"

    if [ "${versioning+x}" = "x" ] && [ "$versioning" != "unversioned" ]; then
      echo "cfsetxspeed.sh: inconsistent versioning" >&2
      exit 1
    else
      versioning="unversioned"
    fi

  else
    echo "cfsetxspeed.sh: no undefined reference to ${symbol}" \
         "in ${probe_executable}" >&2
    exit 1
  fi
done
