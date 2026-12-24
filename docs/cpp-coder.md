# cpp-coder

cpp-coder makes an agent write clean, well-organized C++ with a consistent style and a clear file structure. It covers new code and cleanup of existing code. Cleanup must not change what the code does.

## Example

Before:

```cpp
// Adds a label to the store
bool LabelStore::add(Label value) {
    // check if the id is valid
    if (value.id == 0 || value.text.empty()) {
        return false;
    }
    const bool exists = find(value.id) != nullptr;
    if (exists) {
        return false;
    }
    // add the label
    labels.push_back(std::move(value));
    return true;
}
```

After:

```cpp
bool LabelStore::Add(Label Value)
{
	if (!Value.Id || Value.Text.empty()) return false;
	if (Find(Value.Id)) return false;

	m_Labels.push_back(std::move(Value));
	return true;
}
```

## The style

- Tabs, with braces on their own lines. Short guards and one-line functions stay on one line.
- Blank lines separate the steps of a function.
- `m_Name` for members, `g_Name` for globals, `lowerCamel` for locals, and `PascalCase` for types, functions and parameters.
- Few comments. Notes about an original binary, such as offsets and vtable entries, stay.
- Declarations in `.hpp`, implementations in `.cpp`, in the same order.

The full rules are in [SKILL.md](../skills/cpp-coder/SKILL.md) and [formatting.md](../skills/cpp-coder/references/formatting.md).

## Use it

Ask for a change as usual and mention the skill once:

> Use cpp-coder. Add a method that removes a label by its ID.

For a cleanup, name the files:

> Use cpp-coder to clean up `LabelStore.hpp` and `LabelStore.cpp`.

If your project mostly follows this style, the agent also fixes inconsistencies in the files it works on. If it consistently uses another style, the agent asks before converting anything. Code between `clang-format off` and `clang-format on` stays as it is.

The skill also covers where new files go as a project grows. The agent asks before it moves existing files.

## Use it with code-patcher

[code-patcher](code-patcher.md) handles the delivery, so you get the C++ change as a patch that you apply yourself:

> Use cpp-coder and code-patcher. Add a method that removes a label by its ID.
