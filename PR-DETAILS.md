## Description

This pull request introduces two fully-functional smart contracts that form the core of the Meeting Evasion Orchestrator system. The contracts enable users to generate believable calendar conflicts and professional decline messages on the blockchain.

## Changes

### New Contracts

#### 1. `calendar-clash-synthesizer.clar` (210 lines)
A comprehensive contract for managing calendar events and conflicts:

**Features:**
- Create calendar events with customizable categories (8 types including client meetings, team standups, doctor appointments, etc.)
- Pre-populated event title templates with multiple variants per category
- Event overlap detection and conflict checking
- User-specific event tracking and management
- Event activation/deactivation controls

**Public Functions:**
- `create-event`: Generate new calendar events with timestamps, duration, and category
- `deactivate-event`: Remove events from active status
- `check-conflict`: Verify time overlap between events

**Read-Only Functions:**
- `get-event`: Retrieve event details by ID
- `get-user-event-count`: Check total events for a user
- `get-user-event-by-index`: Access user events by index
- `get-event-title`: Fetch template titles
- `get-total-events`: System-wide event counter

#### 2. `polite-regret-compiler.clar` (270 lines)
A sophisticated contract for generating professional decline messages:

**Features:**
- Template-based message system with opening, body, and closing components
- 4 tone types: formal, casual, apologetic, brief
- 8 decline reason categories
- 10-level sincerity adjustment system with semantic modifiers
- Complete decline history tracking per user

**Public Functions:**
- `generate-decline`: Create decline messages with custom tone, reason, and sincerity
- `archive-decline`: Archive old decline messages

**Read-Only Functions:**
- `get-decline`: Retrieve decline details
- `get-template`: Access message templates
- `get-sincerity-modifier`: Fetch sincerity level modifiers
- `get-user-decline-count`: Track user decline history
- `get-user-decline-by-index`: Access declines by index
- `get-total-declines`: System-wide decline counter

## Technical Details

### Architecture
- **No cross-contract dependencies**: Each contract operates independently
- **Comprehensive data storage**: Maps for events, declines, templates, and user tracking
- **Input validation**: All public functions validate parameters before execution
- **Error handling**: Clear error codes with descriptive constants

### Data Structures

**calendar-clash-synthesizer:**
- Events map with creator, title, timestamps, duration, category, and status
- User-event mappings for efficient lookup
- Pre-initialized title templates (16 variants across 8 categories)

**polite-regret-compiler:**
- Declines map with creator, reason, sincerity, tone, and timestamp
- Template map with structured message components
- Sincerity modifiers for adjustable message tone
- User-decline mappings for history tracking

## Testing

Both contracts have passed `clarinet check` with the following results:
- ✔ 2 contracts checked
- All syntax validated
- 8 warnings (standard Clarity type checking - expected for uint parameters)
- No errors

## Code Quality

- **Line count**: Both contracts exceed 150 lines as required
- **Clarity syntax**: Clean, idiomatic Clarity code throughout
- **Comments**: Comprehensive section headers and inline documentation
- **Constants**: Well-defined error codes and category constants
- **Naming**: Descriptive variable and function names

## Contract Addresses

Contracts will be deployed on Stacks blockchain:
- `calendar-clash-synthesizer.clar`
- `polite-regret-compiler.clar`

## Security Considerations

- All event and decline data is publicly visible on-chain
- User-specific functions check `tx-sender` for authorization
- No external dependencies or trait implementations
- Input validation prevents invalid state

## Future Enhancements

Potential improvements for future iterations:
- Additional event categories and templates
- Custom user-defined templates
- Event modification functionality
- Batch operations for multiple events/declines
- Integration with off-chain calendar systems

## Breaking Changes

None - this is the initial implementation.

## Dependencies

- Stacks blockchain
- Clarity language
- Clarinet development environment

## Checklist

- [x] Contracts pass `clarinet check`
- [x] Code exceeds 150 lines per contract
- [x] No cross-contract calls or traits
- [x] Clean Clarity syntax used throughout
- [x] Comprehensive error handling
- [x] Read-only functions for data access
- [x] User-specific tracking implemented
- [x] Documentation included in code
