# Compact, readable formatting

Choose layout by visual complexity and the role of the code. Preserve a good existing choice. Allman braces apply to blocks that need multiple lines, not to every brace in the language. Do not use a formatter's line count or column limit as the decision maker.

Most snippets have no comments because ordinary code should have none. The few that do show the layout of comments that already exist or pass the test in [SKILL.md](../SKILL.md#comments). They are not a reason to add similar ones.

These snippets show layout within existing code. Resolve their referenced types and operations from the actual program rather than inventing APIs or copying example policy values.

- [Compact expressions and small blocks](#compact-expressions-and-small-blocks)
- [Loops and prominent exits](#loops-and-prominent-exits)
- [Logical blocks inside functions](#logical-blocks-inside-functions)
- [Region marker macros](#region-marker-macros)
- [Independent try and catch layouts](#independent-try-and-catch-layouts)
- [Namespaces and template headings](#namespaces-and-template-headings)
- [Class boundaries and constructor indentation](#class-boundaries-and-constructor-indentation)
- [Grouped validation expressions](#grouped-validation-expressions)
- [Aligned comments and indented notes](#aligned-comments-and-indented-notes)
- [Braced initialization](#braced-initialization)
- [Scalar tables and constant data](#scalar-tables-and-constant-data)
- [Switch layout](#switch-layout)
- [Global includes before local includes](#global-includes-before-local-includes)
- [Packed declarations](#packed-declarations)
- [Multiline string initializers](#multiline-string-initializers)

## Compact expressions and small blocks

Keep the one-return predicates and small named lambda inline:

```cpp
std::string key = line.substr(pos, eq - pos);
key.erase(std::remove_if(key.begin(), key.end(), [](unsigned char Ch) { return std::isspace(Ch); }), key.end());

const auto archive = [&](unsigned Index) { return std::filesystem::path(Filename + "." + std::to_string(Index)); };

const auto visit = [&](const Entry& Value) { if (Value.Active) Write(Value); };
```

Keep the entire whitespace-removal call on one line, not just its predicate. Apply the same choice to calls of comparable visual length and complexity, including a predicate that explicitly compares the result with zero. Do not break before the lambda merely to satisfy a nominal 80/100-column setting. Do not expand the predicate and then strand `key.end()` on its own line. If the enclosing call is substantially wider or more complex than this example, retain the short lambda and wrap the outer arguments with one continuation indent.

Keep a familiar cleanup-and-return pair compact when both actions and the condition remain easy to scan. This example preserves an already justified C++20 hint:

```cpp
if (!stmt) [[unlikely]] { lock.unlock(); return nullptr; }
```

Keep a recurring log/disconnect/return handler together when the project uses it as familiar failure boilerplate. Three statements alone do not make it a substantial block:

```cpp
auto stmt = database->PreparedStatement(Query);
if (!stmt || !stmt->Statement()) [[unlikely]] { LOG(ERROR) << "[" << worker->Name() << "][Load] failed to create statement"; worker->Close(conn); return; }
```

Expand unfamiliar multi-step recovery, nested decisions, an `if/else` body, or a line that becomes genuinely unwieldy. Do not infer that every logging or cleanup sequence deserves compression. Preserve checks, log arguments, ownership actions, captures, and evaluation order.

Compact a genuinely trivial out-of-line function, but leave a longer single-return body as a multiline function:

```cpp
bool Token::Generate(std::string& Out) { return Crypto::RandomId(Out); }

bool Auction::BiddingOpen(uint64_t Now) const noexcept
{
	return m_Running && ((m_Stage == Stage::Preview && Now < m_PreviewEnd) || (m_Stage == Stage::Bidding && Now < m_Deadline));
}
```

Keep manageable signatures and expressions on one line. These do not need a wrap after the third parameter or at the first `&&`:

```cpp
bool FitsOnPage(const Size& Content, const Margins& Space, const Size& Page) noexcept
{
	return Content.Width + Space.Left + Space.Right <= Page.Width && Content.Height + Space.Top + Space.Bottom <= Page.Height;
}
```

Keep a straightforward calculation compact even when wider than a conventional formatter limit:

```cpp
double limit = (std::max)({ config.MinimumRate, config.BaseRate + bonus(Usage.Rate), config.BaseBurst + bonus(Usage.BurstRate), config.BasePeak + bonus(Usage.PeakRate) });
```

Decide from the complete line and its logical density. Wrap when substantially longer or harder to parse. Neither a small fixed column limit nor the presence of an old line break is sufficient reason to wrap. Leave dense multi-field validators grouped as shown below.

## Loops and prominent exits

Keep related setup and a straightforward one-action loop together:

```cpp
items.resize(Count);
for (std::size_t i = 0; i != Count; ++i) items[i] = MakeItem();

auto deadline = Clock::now() + Timeout;
```

Use vertical emphasis for important loop decisions. In this existing polling flow, the skip and completion exit remain visible on their own lines:

```cpp
while (true)
{
	bool allReady = true;

	for (auto& entry : Entries)
	{
		if (entry.IsReady())
			continue;

		if (!Prepare(entry))
			allReady = false;
	}

	if (allReady)
		return true;

	if (IsExpired())
		return false;

	WaitForRetry();
}
```

Do not collapse these exits just because their text is short. Reserve compact guards for cases where a separate line adds no useful emphasis. Preserve loop conditions, retry behavior, and evaluation order.

## Logical blocks inside functions

Give preparation, validation, substantial state updates, and the final result distinct visual groups:

```cpp
bool SeedSession(State& Client, uint32_t Tier, bool AllowResume, const Limits& Bounds, uint64_t NowMs) noexcept
{
	const auto& data = Config::Get();
	Quota quota = Tier <= data.TrialMaxTier ? data.TrialQuota : data.RegularQuota;

	if (!Seed(Client, quota, Bounds, NowMs)) return false;

	Client.Tier = Tier;
	Client.ResumePending = true;
	Client.AllowResume = AllowResume;
	Client.QuotaObserved = false;

	return true;
}
```

Let blank lines mark the phases. Do not label them. When a comment passes the test, attach it to its operations with a blank line above it:

```cpp
dropped.Count = Rx.CriticalQueue.size() + Rx.NormalQueue.size();
dropped.Bytes = std::exchange(Rx.QueuedBytes, 0);

// closing must not allocate, so clear in place instead of swapping in new deques
Rx.CriticalQueue.clear();
Rx.NormalQueue.clear();
```

Keep related operations together while separating setup, substantial loops, and finalization. A final append and return can form one block:

```cpp
std::vector<uint32_t> ids;
ids.reserve(Entries.size());

for (const auto& entry : Entries)
	if (entry.Active) ids.push_back(entry.Id);

std::sort(ids.begin(), ids.end());
std::string result = "[";
result.reserve(ids.size() * 11 + 2);

for (uint32_t id : ids)
{
	if (result.size() > 1) result += ',';
	result += std::to_string(id);
}

result += ']';
return result;
```

Keep an opening guard, guarded access, validation and the successful read in distinct groups. Apply the same spacing inside the loop. The cursor advance and compaction finish the read, so its result belongs on the very next line.

```cpp
ReadResult ReportQueue::Take(Mode Current, Report& Out)
{
	if (Current != Mode::Active) return ReadResult::Paused;

	std::lock_guard lock(m_Mutex);
	if (m_ReadPos == m_Reports.size()) return ReadResult::Empty;

	const auto& report = m_Reports[m_ReadPos];
	for (const auto& cell : report.Cells)
	{
		const auto* column = m_Schema.Find(cell.ColumnId);
		if (!column) return ReadResult::Invalid;

		auto status = column->Check(cell.Value);
		if (status == CellStatus::Pending) return ReadResult::Pending;
		if (status == CellStatus::Invalid) return ReadResult::Invalid;
	}

	Out = report;
	++m_ReadPos;
	CompactConsumed();
	return ReadResult::Ready;
}
```

Keep a single update beside its return too. When the tail summarizes several independent updates, as in `SeedSession`, a separate return can be clearer. Keep an existing comment attached to its check, including one in the middle of a group of related guards.

Separate independent adjacent lock scopes and the next distinct phase. Keep all scopes and operations exactly where they were:

```cpp
Metrics out;
out.Running = m_Running.load(std::memory_order_acquire);
{
	std::shared_lock lock(m_ConnectionsMutex);
	out.Connections = m_Connections.size();
}

{
	std::lock_guard lock(m_QueueMutex);
	out.SendCommands = m_Queue.size();
	out.SendBytes = m_QueuedBytes;
}

out.Pending = m_Pending.load(std::memory_order_relaxed);
out.Received = m_Received.load(std::memory_order_relaxed);

return out;
```

A local RAII cleanup type and its instance can occupy one visual block between resource acquisition and the work it protects. Preserve its scope and construction point. Inside a long loop, separate related lookups from an independent group of eligibility checks, then keep the actual operation with its result checks. After the loop, separate publication of pending work, a timing check and the final update when they serve distinct purposes.

## Region marker macros

Some macros only open or close a region, for example for code protection or profiling. A marker between two blank lines takes three lines and separates nothing. When the body has its own blank lines, attach the begin marker to the setup line above it and the end marker to a lone `return` below it:

```cpp
Verdict Judge(const Manifest& Release, const Version& Own) noexcept
{
	Verdict verdict = Verdict::Accept;
	bool unknown = HasUnknownEntry(Release);
	REGION_BEGIN("Release.Judge");

	if (Release.Required > Own) verdict = Verdict::NeedsUpdate;
	else if (unknown) verdict = Verdict::UnknownEntry;

	REGION_END;
	return verdict;
}
```

Keep a blank line after the end marker when several statements follow it. They form their own group:

```cpp
	HttpRequest request;
	REGION_BEGIN("Client.Request");

	request.Method = Method;
	request.Body = std::move(Body);

	REGION_END;

	AddAccessHeader(request);
	return request;
```

When a region holds one statement, the markers hug it and the blank lines go outside:

```cpp
	bool ready = false;

	REGION_BEGIN("App.Ready");
	ready = CacheReady();
	REGION_END;

	return ready;
```

Change only blank lines here. The markers define which code is protected or measured, so no statement may cross one.

## Independent try and catch layouts

Keep a short try and short catch on separate single lines:

```cpp
try { return Connection->IsReady(); }
catch (...) { return false; }
```

Expand only the body that needs room:

```cpp
try
{
	++attempts;
	return Connection->IsReady();
}
catch (...) { return false; }
```

Keep an existing or justified rationale inside an empty catch, even beside a multiline try:

```cpp
try
{
	std::string text = BuildMessage();
	WriteToTerminal(text);
}
catch (...) { /* file output already completed */ }
```

An existing trailing rationale is equally valid. Keep exactly one space inside the empty braces and before this solitary comment:

```cpp
catch (...) { } // callback construction can allocate before enqueue is entered
```

A log line and the single reaction that follows it are one operation. Keep them together in each catch:

```cpp
catch (const sql::SQLException& e)
{
	LOG_LIMITED("orders/import/database", ERROR) << "[" << worker->Name() << "][Import] SQL exception: " << e.what();
	unavailable();
}
catch (...)
{
	LOG_LIMITED("orders/import/database", ERROR) << "[" << worker->Name() << "][Import] unknown exception";
	unavailable();
}
```

A longer try that binds parameters, executes and reads the result gets a group per phase. Inside the catch, an early exit for a specific error stands apart from the general log. The fallback `return` after the whole sequence also gets its own line group:

```cpp
int OrderStore::Archiving(const char* Value)
{
	if (!m_Database) [[unlikely]] return -1;

	try
	{
		auto stmt = m_Database->PreparedStatement("CALL set_archiving(?)");
		if (!stmt || !stmt->Statement()) [[unlikely]] return -1;
		if (Value) stmt->Statement()->setString(1, Value);
		else stmt->Statement()->setNull(1, sql::DataType::VARCHAR);

		auto res = ExecutePreparedResultSet(stmt);
		if (!res || !res->next() || res->getUInt("result") != 0) [[unlikely]] return -1;

		return res->getUInt("archiving") ? 1 : 0;
	}
	catch (const sql::SQLException& e)
	{
		// ER_SP_DOES_NOT_EXIST: database migration 0012 is missing
		if (e.getErrorCode() == 1305) return -2;

		LOG_LIMITED("orders/database_error", ERROR) << "[Orders][Archiving] SQL error " << e.getErrorCode();
	}
	catch (const std::exception& e) { LOG_LIMITED("orders/handler_exception", ERROR) << "[Orders][Archiving] exception: " << e.what(); }

	return -1;
}
```

Do not pack these phases together to save lines, and do not split the log from its reaction in the short catches above.

A simple conditional without an `else` can also fit in a short try. Use a multiline body for `if/else` logic or several meaningful operations. Do not impose matching heights on all the clauses, convert between the two rationale forms, create a comment-only three-line catch, pad an isolated comment with tabs, or produce `{  }`.

## Namespaces and template headings

```cpp
namespace Parser { struct State; }

namespace Storage
{
	struct Index;
	struct Record;
}

template<typename T> class Holder
{
	static_assert(sizeof(T) > 0, "T must be complete");

public:
	T Value { };

};
```

Keep one short forward declaration in one line. Use a multiline namespace for multiple declarations.

Do not pad a namespace. Its first declaration follows `{` directly and its `}` follows the last declaration directly, at every nesting level. A class inside it keeps its own padding:

```cpp
namespace Platform
{
	namespace Limits
	{
		inline constexpr std::size_t PathChars = 260;
	}

	class Error : public std::runtime_error
	{

	public:
		Error(const char* What, DWORD Code) : std::runtime_error(What), m_Code(Code) { }

		DWORD Code() const noexcept { return m_Code; }

	private:
		DWORD m_Code;

	};

	std::wstring Widen(std::string_view Utf8);
}
```

A preprocessor conditional at the start of the body keeps one blank line above it, since its directives sit at column zero and would otherwise run into the brace:

```cpp
namespace App
{
	namespace
	{

#ifdef DEVELOPER_BUILD
		constexpr std::string_view BuildIdentity = "developer";
#else
		constexpr std::string_view BuildIdentity = "distribution";
#endif

		bool IsConsistent() noexcept { return DeveloperFeatures == (BuildIdentity == "developer"); }
	}
}
```

Keep a short template/class heading together, while leaving the class body structured normally. Wrap genuinely long template heads or constraints.

## Class boundaries and constructor indentation

Remove outer blank-line padding from a class whose only member is one function, even if that function has a substantial body. Keep useful logical spacing inside the function:

```cpp
class IssueCounter final : public LogCallback
{
	void Handle(const LogData* Data) override
	{
		if (!Data) return;

		RecordIssue(*Data);
		NotifyObservers();
	}
};
```

For classes with several member groups, pad the outer braces by one blank line. Put leading `static_assert` declarations, as in `Holder` above, and leading `friend` declarations immediately after the opening brace. Separate that group from the following access section:

```cpp
class SharedValue
{
	friend class ValueStore;

private:
	Storage* m_Storage = nullptr;

};
```

Keep an indented constructor body internally consistent. Here the initializer continuation and both body braces are at the same level, and the statements are one level deeper:

```cpp
class Executor
{

public:
	Executor(const std::string& Name, size_t ThreadCount)
		: m_Name(Name)
		{
			static_assert(IsScheduleValid(), "schedule must cover every priority");
			Start(ThreadCount);
		}

private:
	std::string m_Name;

};
```

Do not leave the constructor statements level with its opening brace or move just the closing brace back to the signature's column. Keep compact empty constructors compact. Preserve access and initialization order.

In a file logger, finding the directory and checking it form one constructor block. Formatting the path and checking its length form the next. Opening `m_File` starts the last block. A write method can likewise group the lock and limit guard, line formatting and its check, then the write and its fallback. Keep a straightforward formatting call together when the last argument would otherwise sit alone. A single guarded close fits in an inline destructor.

## Grouped validation expressions

Keep bounds for a field together and wrap between logical groups:

```cpp
bool IsValid() const noexcept
{
	return EntryCount >= 1 && EntryCount <= 65536 &&
		RetryLimit > 0 && RetryLimit <= 10 &&
		TimeoutMs > 0 && TimeoutMs <= 30000 &&
		QueueBytes >= 1024 && QueueBytes <= 1048576 &&
		TotalBytes >= QueueBytes && TotalBytes <= 16777216;
}
```

Do not flatten this into one long return line or split every comparison onto its own line. Preserve meaningful existing group boundaries. Use one continuation indentation level, not padding to the far-right position of the first expression. Avoid extensive horizontal scrolling without enforcing a rigid small column limit on all code.

Distinguish that independent-field validator from a cohesive eligibility condition. A readable set of prerequisites for one operation can stay together even with more than two terms:

```cpp
if (used > budget && ApprovedGrant && IsInRange(*ApprovedGrant) && Client.BurstSlot && Client.BurstEpoch && Client.BurstUntilMs && NowMs <= Client.BurstUntilMs)
{
	ApplyBurstCredit();
}
```

Keep short-circuit order and the body shape intact. Do not wrap merely at an arbitrary term count, or use this example to flatten unrelated field checks.

Keep a blank line between a batch of writes and the return that combines their results.

```cpp
bool headerOk = Out.WriteHeader();
bool namesOk = Out.WriteNames();
bool rowsOk = Out.WriteRows();
bool indexOk = Out.WriteIndex();
bool footerOk = Out.WriteFooter();

return headerOk && namesOk && rowsOk && indexOk && footerOk && Out.Commit(IndexOffset, EntryCount);
```

Keep the final call on the return line when the whole expression reads this easily. The five writes still run in order. Only the commit is conditional on all five results.

## Aligned comments and indented notes

This section covers the layout of reverse-engineering notes, comments that already exist, and the rare ordinary note that passes the test. Do not add a column of explanations because an example here has one.

Recompiled classes record the facts of the original binary. Follow the project's notation when it has one:

```cpp
// size: 0x20
// vtable: 0x00701C38, 3 entries
class CElement
{

public:
	virtual ~CElement();			// vf00 0x00401340
	virtual void Update(float);		// vf01 0x004013C0
	virtual bool IsHidden() const;	// vf02 0x00401410 refs: CWindow::Paint, CDialog::Close

private:
	uint32_t m_Id;					// +0x04
	float m_Width;					// +0x08
	uint8_t m_Pad0C[0x14];			// +0x0C unknown

};
```

Keep a solitary, ungrouped single-line note close to its code using exactly one space. An adjacent uncommented declaration does not make an alignment group:

```cpp
namespace FieldLimits
{
	constexpr size_t NameLengthMax = 31;
	constexpr size_t PathLengthMax = 259; // native 260-byte field includes its terminator
}
```

Preserve existing inline enum notes using real tabs for their column. Keep each connected explanation on one line when readable, including the arrow and the consequence:

```cpp
enum class HandleResult
{
	Ok,			// packet was handled successfully
	Async,		// success -> don't handle further packets until asynchronous database work is done
	Disconnect	// error -> disconnect the client
};
```

Do not turn the status word and its explanation into separate comments above each enumerator. If a note truly needs multiple lines, leave its first line beside the entry and align each following `//` directly below the first `//`. Keep these continuations attached, without blank lines or insertion between an unrelated entry and its own note.

Preserve the same arrangement for existing notes on related settings, even when a blank line separates their logical subgroups:

```cpp
size_t MaxEventsPerTurn = 32;		// max events before the next worker gets a turn
size_t MaxIoCommandsPerTurn = 64;	// max queued commands drained before yielding

size_t IoWeight = 1;				// polling priority -> example:
									// weights 1 and 4 poll the first worker once and the second four times
```

Keep that two-line explanation beside the setting, with both comment markers in the same column. The solitary-note rule does not override an established comment table or a trailing note's continuation. Split only when necessary for readability, not after every arrow or short phrase.

Choose a tab stop after the longest code entry in the group. Comparable records can share a file-wide column, such as these short wire-offset notes, even across declaration or pragma boundaries:

```cpp
struct PositionFields
{
	uint8_t Flags;			// +4
	float Height;			// +5
};

struct StatusFields
{
	uint8_t StatusA;		// +4
	uint8_t StatusB;		// +5
};
```

These are layout fragments, not packed wire definitions. Preserve the actual program's packing and assertions. Do not align unrelated comments in a file or let a long code outlier push the column far right. Prefer an aligned continuation when a related note needs wrapping. Move it above the code only when the inline/continued form becomes genuinely unsuitable. Preserve the meaning and keep the explanation attached.

In a record table, scan down each field *inside* the comments. Here the ID and event share a cell. The filenames start in one column and the optional preset names start in another.

```cpp
constexpr SoundCue Cues[] =
{
	{ Wave::Sine,    30 },		// 0 message		message.wav		Sine1
	{ Wave::Square, 100 },		// 1 disconnect		disconnect.wav	SquareHigh2
	{ Wave::Sine,    12 },		// 10 ping			ping.wav
};
```

Choose a common tab stop for each field after the widest ordinary entry in the preceding column. Expand tabs at the project's tab width to check what the editor will show. Rows with shorter text may need extra tabs. Preserve the data and labels exactly. Omit padding for a missing final field and keep prose comments as prose.

Preserve labeled-note alignment and continuation indentation inside comments:

```cpp
// todo:	tune the delay from representative measurements
//			retain the current behavior until then
constexpr std::chrono::milliseconds RetryDelay { 1000 };
```

Keep existing useful tab indentation even when it conveys nesting instead of exact label alignment. Do not replace it with one space after `//`. Preserve concise lowercase fragments, identifier spelling, and the absence of sentence-ending periods.

## Braced initialization

```cpp
constexpr std::chrono::milliseconds GracePeriod { 1000 };
State state { };
auto record = Record { Id, Size };
```

Keep a space before the opening initializer brace and inside the brace pair. An empty pair has one interior space total: `{ }`, never `{  }`. Apply the same empty-pair spacing to function bodies and catches. Do not rewrite a constructor call or change initialization semantics just to introduce this spelling.

## Scalar tables and constant data

Give a multiline homogeneous table regular rows and separate it from the code that follows:

```cpp
constexpr uint16_t Extra[] =
{
	0x20AC, 0xFFFD, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021,
	0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0xFFFD, 0x017D, 0xFFFD,
	0xFFFD, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
	0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0xFFFD, 0x017E, 0x0178
};

std::string out;
out.reserve(Message.size());
```

Prefer 4, 8, 16, or 32 elements per complete row, choosing a readable even width no greater than 32. Preserve a meaningful existing table shape when its domain requires one. Keep any incomplete last row short: never pad, discard, reorder, or change values for symmetry. Preserve `= { ... }` versus direct-list initialization, storage duration, and qualifiers.

Keep a small local table in its function. When designing or deliberately restructuring large datasets, place them in appropriate constant-data/asset files without changing linkage, initialization, lifetime, or build coverage. Do not manufacture files for tiny tables or relocate existing definitions during formatting alone. Short named record/schema declarations are not scalar grids and may remain inline.

For a multiline record array, give each record a row and keep the outer braces separate. Preserve existing aggregate brace levels:

```cpp
static constexpr std::array<CodeLabel, 4> Labels =
{ {
	{ 10, "idle" },
	{ 20, "ready" },
	{ 30, "busy" },
	{ 40, "done" }
} };
```

Do not append the first record to `{ {` or the closing outer braces to the last record. Retain the exact values, strings, escapes, qualifiers, and initialization form.

## Switch layout

Keep named enum/symbolic cases in a vertical list when they share an outcome, even for three short names. Do not compress them into `case Vote::Accept: case Vote::Reject: case Vote::None:`:

```cpp
bool IsValidVote(Vote Value) noexcept
{
	switch (Value)
	{
	case Vote::Accept:
	case Vote::Reject:
	case Vote::None:
		return true;

	default:
		return false;
	}
}
```

Reserve horizontal label lists for raw numeric IDs. One named label with its own simple mapping may still share a line with its result, as below. Preserve label order, shared outcomes, and fallthrough.

In a dense switch over named labels, the first and last rows touch the braces on the lines above and below. Tab-align the start of each mapped return, including `default`. Count from the start of the source line at the project's tab width. A short label can need several tabs to land in the same column. A stacked fallthrough label leaves that column intact.

```cpp
const char* Describe(Status Value) noexcept
{
	switch (Value)
	{
	case Status::Closed:	return "closed";
	case Status::QueueFull:	return "queue full";
	case Status::Invalid:	return "invalid input";
	case Status::Timeout:	return "timed out";
	case Status::Unknown:
	default:				return "unknown";
	}
}
```

For grouped numeric cases, keep one blank line inside both braces and choose return columns per local group. A long label row can stay intact while its return moves below. Do not make all groups share the widest group's column or cram an outlier into a single-space gap:

```cpp
double ShippingFactor(uint32_t Zone) noexcept
{
	switch (Zone)
	{

	case 20: case 21:					return 1.2;
	case 22: case 23: case 24: case 25:	return 1.5;

	case 31: case 32: case 33: case 34: case 71: case 72: case 110:
		return 1.8;

	case 41: case 42:	return 2.1;
	case 45: case 46:	return 2.4;
	case 48: case 49:	return 2.7;
	case 120: case 121:
		return 3.0;

	case 10: case 11: case 12: case 13: case 14: case 15: case 16: case 17:
	case 51: case 52: case 53: case 54: case 55: case 56:
		return 1.0;

	default: return 5.0;

	}
}
```

The first mapping group uses a wider column than the later short pairs. Give the longer `case 120: case 121:` row its own return rather than crowding the short pairs' column, even if one space could technically fit it. This is a visual grouping choice, not a rule based on the number of digits or labels. Wrap a label row only if that row itself needs it.

Here `default` is a separate fallback after a substantial group, so use one space before its return. In a simple mapping table, align the default with its peers instead. A separated table-style default can retain its meaningful column, and a clearly grouped two-line fallback can remain two lines. Do not impose one default spelling everywhere.

The same separation applies to a numeric whitelist whose many labels share a success path:

```cpp
switch (Code)
{

case 150:
case 300: case 301: case 302: case 305: case 306: case 307:
case 310: case 311: case 312: case 315: case 316: case 317:
	return true;

default: return false;

}
```

In a short action table, keep the label, call and terminal `break;` on one row. Align the calls. The setup used by the switch belongs beside it. Here the earlier lookup and the cached setting each stay beside their own guard.

```cpp
void Record(Stage Where, unsigned Id)
{
	const char* label = FindLabel(Id);
	if (!label) return;

	static const bool enabled = TracingEnabledAtStartup();
	if (!enabled) return;

	static TraceLog log;
	switch (Where)
	{
	case Stage::Read:		log.Write("read", label); break;
	case Stage::Checked:	log.Write("checked", label); break;
	case Stage::Saved:		log.Write("saved", label); break;
	}
}
```

In a mixed switch, align adjacent compact returns or calls even when other arms have bodies. A predicate can start in the return column and continue one level in from the case label on the next line. Stack shared labels in source order. Give a crowding action an indented body line, where a short terminal `break;` can still follow it. A separate `default: break;` can stay compact. For a scoped case, keep one blank line inside both switch braces and put its unconditional break beside its own closing brace.

```cpp
switch (Operation)
{

case Action::Send:
{
	if (!Send())
	{
		RecordFailure();
		CloseChannel();
		ScheduleRetry();
	}
	else needsFlush = true;
} break;

default: break;

}
```

Preserve fallthrough, lifetime boundaries, and which loop or switch a `break` exits. Do not move an inner loop's break to the case boundary or add a break to a fallthrough case. A multiline case and a compact mapping case can coexist.

## Global includes before local includes

```cpp
#include <chrono>
#include <sstream>

#include "../config/Build.hpp"

#include "Worker.hpp"
```

Keep angle-bracket groups first and alphabetical within each group. Do not promote a local build/configuration header merely because of its name. Make only the narrow, verified dependency or explicit build-rule exceptions described in the main skill.

## Packed declarations

```cpp
#pragma pack(push, 1)
struct WireHeader
{
	std::uint16_t Kind;
	std::uint16_t Size;
};

static_assert(sizeof(WireHeader) == 4, "wire header must be 4 bytes");
#pragma pack(pop)
```

Put no blank line after the push or before the pop. Keep the declaration and its assertion group separated by one blank line. Never change the pack value, member order, asserted contract, or packing boundaries as a formatting edit.

## Multiline string initializers

Start a long adjacent-string block below the declaration and indent one level from it:

```cpp
namespace Logging
{
	inline constexpr char DefaultConfig[] =
		"* GLOBAL:\n"
		"    ENABLED = true\n"
		"    TO_FILE = true\n"
		"* WARNING:\n"
		"    FLUSH_INTERVAL = 1\n";
}
```

Keep a short single literal on its declaration line. Do not attach the first fragment of a multiline block to `=` and then pad every other fragment to that far-right column. Preserve all whitespace and escapes inside the literals exactly.
