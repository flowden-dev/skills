# C++ style examples

Use these independent examples for file organization and idioms. Apply [formatting.md](formatting.md) for compact blocks, wrapping, and alignment. Adapt names and contracts to the actual task. The paired example is valid C++17 and newer.

- [Paired declaration and implementation](#paired-declaration-and-implementation)
- [Header-only template](#header-only-template)
- [Comments to leave out](#comments-to-leave-out)
- [String initialization and local const](#string-initialization-and-local-const)
- [User-adjustable limits](#user-adjustable-limits)
- [Wire types and justified literals](#wire-types-and-justified-literals)
- [Harmonizing existing code](#harmonizing-existing-code)
- [Selective branch hints](#selective-branch-hints)

## Paired declaration and implementation

`LabelStore.hpp`

```cpp
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

struct Label
{
	std::uint32_t Id = 0;
	std::string Text;
};

class LabelStore
{

public:
	bool Add(Label Value);
	const Label* Find(std::uint32_t Id) const noexcept;
	void Clear() noexcept;

	std::size_t Count() const noexcept { return m_Labels.size(); }

private:
	std::vector<Label> m_Labels;

};
```

`LabelStore.cpp`

```cpp
#include <algorithm>
#include <utility>

#include "LabelStore.hpp"

bool LabelStore::Add(Label Value)
{
	if (!Value.Id || Value.Text.empty()) return false;
	if (Find(Value.Id)) return false;

	m_Labels.push_back(std::move(Value));
	return true;
}

const Label* LabelStore::Find(std::uint32_t Id) const noexcept
{
	auto it = std::find_if(m_Labels.begin(), m_Labels.end(), [Id](const Label& Value) { return Value.Id == Id; });
	return it != m_Labels.end() ? &*it : nullptr;
}

void LabelStore::Clear() noexcept { m_Labels.clear(); }
```

`LabelStore` owns `m_Labels`. Both its inline and out-of-line methods use that spelling. `Label::Id` is a public record field, `Id` is a parameter and `it` is local. A file-private pending flag would be `g_MessagePending`, even in an unnamed namespace. A function-local `static` logger would still be `log`.

## Header-only template

Keep a genuinely small template in a header instead of manufacturing a `.cpp` file. Separate its interface and storage with one blank line.

```cpp
#pragma once

#include <utility>

template<typename T> class ValueBox
{

public:
	explicit ValueBox(T Value) : m_Value(std::move(Value)) { }

	T& Get() noexcept { return m_Value; }
	const T& Get() const noexcept { return m_Value; }

private:
	T m_Value;

};
```

## Comments to leave out

These comments were accurate when someone wrote them. `MaxUploadAttempts` is 5 now, and the cache moved to another class:

```cpp
// try the upload up to 3 times, 500 ms apart
for (unsigned attempt = 0; attempt < MaxUploadAttempts; ++attempt)
{
	// send the file and stop on success
	if (Send(File)) return true;

	// wait before the next attempt
	Sleep(UploadRetryDelayMs);
}

// the session cache is cleared by the caller
return false;
```

An agent asked about upload retries now has two answers, and it may skip a cache bug because a comment says the caller handles it. The code needs none of these notes:

```cpp
for (unsigned attempt = 0; attempt < MaxUploadAttempts; ++attempt)
{
	if (Send(File)) return true;

	Sleep(UploadRetryDelayMs);
}

return false;
```

Move a fact into the code when possible. A unit belongs in the name, a relationship in an assertion, and a sentinel in a small function:

```cpp
constexpr std::uint32_t UploadRetryDelayMs = 500;
static_assert(sizeof(PacketHeader) + MaxPayloadBytes <= MaxDatagramBytes, "payload must fit one datagram");

struct ReleaseKey
{
	std::string_view KeyId;
	std::string_view PublicKey;

	bool IsUsed() const noexcept { return !KeyId.empty(); }
};
```

When a note needs two thoughts, write them as a person would. Never join them with `;`:

```cpp
// failed connections of the whole pool
// a database restart breaks every connection at once, so the others are pinged before their next call instead of failing it
std::shared_ptr<std::atomic<uint64_t>> PoolFailures;
```

Not `// failed connections of the whole pool; a database restart breaks ...`.

A note like this one passes the test. The limit comes from an external contract, nothing in the code explains it, and an agent could easily widen the condition:

```cpp
// update-api.md section 2: no other status may be retried
bool busy = result.Status == 503 && result.RetryAfterSeconds >= 1 && result.RetryAfterSeconds <= 5;
```

It names the source and the rule, and leaves the numbers to the code.

## String initialization and local const

Initialize strings with `=` and leave `const` off simple locals:

```cpp
std::wstring RootOfThisExe()
{
	std::wstring exe = Platform::ExePath();
	std::wstring folder = Platform::ParentPath(exe);
	if (!Platform::EqualsIgnoreCase(exe, ProgramIn(folder))) return { };

	bool registered = Platform::EqualsIgnoreCase(Platform::ReadUserString(InstallKey, L"InstallRoot"), folder);
	return registered || Exists(DataFolder(folder)) ? folder : std::wstring();
}
```

Avoid the added `const`:

```cpp
const std::wstring exe = Platform::ExePath();
const bool registered = Platform::EqualsIgnoreCase(installed, folder);
```

New lines follow this even beside existing code that uses the old habit. Here `i` and `now` already had `const`. The added `failures` line does not copy it:

```cpp
const size_t i = (start + offset) % n;
const auto now = std::chrono::steady_clock::now();
uint64_t failures = m_Failures->load(std::memory_order_relaxed);
```

`const` still belongs where it changes what code may do, as in `const Label& Value`, `const char* Text`, `Count() const`, or `static const bool enabled = TracingEnabledAtStartup();`.

## User-adjustable limits

Suppose the application checks preset names against `MaxPresetNameChars` and the database independently stores them in `presets.name VARCHAR(48)`. The compiler cannot see the schema, so this limit gets a reminder. The preview cache sizes itself from its constant and needs none.

```cpp
constexpr std::size_t MaxPresetNameChars = 48; // presets.name in the database must be widened first
constexpr std::size_t PreviewCacheEntries = 16;
```

Name the real dependency and the direction that matters. Matching numeric literals alone do not establish a dependency. When both sides are C++, use a `static_assert` or derive one value from the other.

## Wire types and justified literals

For an existing binary writer, keep the field widths visible. This illustration assumes the writer implements the specified byte order and accepts these numeric types. It is not a replacement writer implementation.

```cpp
#include <cstdint>
#include <limits>

template<typename TWriter>
bool WriteCount(TWriter& Writer, std::uint64_t Count)
{
	if (Count > std::numeric_limits<std::uint16_t>::max()) return false;

	Writer << static_cast<std::uint16_t>(Count);
	return true;
}
```

Assume the writer reports its own write failures through its existing contract. Do not generalize the return value above into an I/O success guarantee.

Keep a verified one-use payload length such as `9` as a literal when the typed field writes beside it show the same layout. Name a shared payload contract or a value such as a configured retry limit. Do not copy an illustrative size into an unverified protocol.

## Harmonizing existing code

In a mostly matching project, normalize an inconsistent implementation automatically. Given declarations in the order `Reset`, then `Used`, reorder independent definitions and format them without changing the operations:

```cpp
std::size_t Counter::Used() const noexcept {return m_Used;}
void Counter::Reset(){m_Used=0;}
```

Produce:

```cpp
void Counter::Reset() { m_Used = 0; }
std::size_t Counter::Used() const noexcept { return m_Used; }
```

Keep these related tiny helpers compact. Do not add `noexcept` to `Reset` merely because its current body looks nonthrowing, and do not reorder storage members to match method order.

For a project that consistently uses a different style, ask before conversion, for example: "This project uses four-space indentation and same-line braces. Should I convert the affected files to cpp-coder style or keep the current style?" An explicit request to convert those files already answers that question. Honor a comment requiring a local layout to persist even when the rest of the project is normalized.

## Selective branch hints

For a C++20 target with supported toolchains, assume a documented hot path receives prevalidated records and a checksum mismatch is exceptional. Express that expectation on the existing failure guard:

```cpp
bool AcceptChecksum(bool ChecksumMatches) noexcept
{
	if (!ChecksumMatches) [[unlikely]] return false;

	return true;
}
```

For a separate path whose representative measurements show strongly favored cache hits, annotate the hit branch without adding a redundant hint to its alternative:

```cpp
int SelectValue(bool CacheHit, int CachedValue, int FallbackValue) noexcept
{
	if (CacheHit) [[likely]] return CachedValue;

	return FallbackValue;
}
```

Treat these premises as illustrative, not measurements of a real project. With unknown cache behavior, omit the hint. For a C++17 target, or a project that prohibits hints, retain the ordinary guards. Preserve both paths and their results in every variant.

Refer to the [C++ likelihood-attribute specification](https://eel.is/c++draft/dcl.attr.likelihood) and [Clang's attribute documentation](https://clang.llvm.org/docs/AttributeReference.html#likely-and-unlikely) for placement and compiler behavior when needed. Do not claim performance gains merely because an annotation compiles.
