+++
draft #true
title "Merge me"
+++

This page describes the syntax of Meddle, the interface description language for Metta, as the `meddle` crate in Vesper implements it today (`libs/meddle`). The language is easy to parse. Documentation comments are kept with the items they describe and are copied into the generated code.

# Files

A component describes each interface it exports in a file of its own, `interfaces/<name>_vN.if`, which holds exactly that interface. The functions it calls in other components are listed in `interfaces/imports.if`, as `uses` declarations.

From an interface file the generator (`meddler`, or the crate build helper) produces a server crate and a client crate.

# Lexical structure

- **Comments:** `#` starts a comment that runs to the end of the line.
- **Documentation comments:** `##` starts a documentation comment. It belongs to the interface, member, field or parameter that follows it. Several `##` lines in a row make one comment.
- **Names:** `[A-Za-z][A-Za-z0-9_]*`.
- **Numbers:** decimal only, `[0-9]+`.
- **Strings:** `"..."` on one line, with no escapes. They are used only for device tree property names and `compatible` strings.
- **Keywords:** `local`, `interface`, `exception`, `type`, `enum`, `record`, `returns`, `raises`, `data`, `channel`, `placement`, `badged`, `lends`, `installs`, `uses`, `via`, `compatible`.
- **Contextual words:** `device`, `component` and `or` are words only inside a `uses` declaration. Elsewhere they are ordinary names; for example, `mailbox_v1` has an enum named `device`.
- **Punctuation:** `{ } ( ) , ; &`.

# Grammar

```ebnf
file      = { interface | uses } ;
interface = { doc } [ "local" ] "interface" name "{" { member } "}" ;
member    = { doc } ( alias | enum | record | exception
                    | data | channel | placement | badged | method ) ;
data      = "data" number ";" ;
channel   = "channel" number ";" ;
placement = "placement" number ";" ;
badged    = "badged" ";" ;
alias     = "type" type name ";" ;
enum      = "enum" name "{" name { "," name } [ "," ] "}" ;
record    = "record" name "{" { field ";" } "}" ;
exception = "exception" name "{" { field ";" } "}" ;
method    = name "(" [ field { "," field } ] ")"
            [ "lends" "(" kind name ")" ]
            [ "installs" "(" name ")" ]
            [ "returns" "(" [ field { "," field } ] ")" ]
            [ "raises" "(" name { "," name } ")" ] ";" ;
field     = { doc } type name ;
type      = name [ "&" ] ;
kind      = "key_table" | "frame" ;
uses      = "uses" name "via" provider { "or" provider }
            "{" name { "," name } [ "," ] "}" ;
provider  = "device" link { "," link } | "component" name ;
link      = name | string | "compatible" string ;
```

The clauses of a method come in a fixed order: `lends`, then `installs`, then `returns`, then `raises`. Members of an interface may come in any order.

# Types

## Built-in types

| Meddle    | Rust   |
|-----------|--------|
| `octet`   | `u8`   |
| `card16`  | `u16`  |
| `card32`  | `u32`  |
| `card64`  | `u64`  |
| `int8`    | `i8`   |
| `int16`   | `i16`  |
| `int32`   | `i32`  |
| `int64`   | `i64`  |
| `boolean` | `bool` |

Each built-in value takes one 64-bit word in a call.

## Defined types

A type is either a built-in or a type defined in the same interface. Names from other interfaces cannot be used; there are no qualified names.

### enum

Lists named values. It takes one word.

```c
enum transfer_kind { control, interrupt, bulk }
```

An enum must have at least one value.

### record

A composite of named fields, in order. It takes the sum of its fields' words.

```c
record version { card16 major; card16 minor; }
```

A record must not contain itself, directly or through other records.

### type alias

Another name for an existing type.

```c
type card32 address;
```

## References

`T&` is a reference to bytes in the interface's shared data area. It is passed as an address and a length (two words). References are allowed only:

- on function parameters, not in results, records or exceptions;
- in `local` interfaces;
- when the interface declares a data area with `data <bytes>;`.

```c
write(octet& bytes) returns (card32 written);
```

# Interface declaration

```c
## One open pipe of a USB host controller.
local interface pipe_v1
{
    data 4096;
    badged;
    enum transfer_kind { control, interrupt, bulk }
    exception stalled {}
    configure(transfer_kind kind, card16 max_packet, card32 interval_ms)
        raises (stalled);
}
```

## Naming and versions

An interface name must end with its version, `name_vN`, for example `audio_v1`.

Other naming rules:

- A type, exception or function name must be unique in its interface.
- A field, parameter, enum value and raised exception must be unique in its list.
- A name must not be a Rust reserved word, and its Rust form must not be one either.
- A name must not clash with what the generator defines in each module: `Exception`, `Error`, `Client`, `Bindings` and `TYPE_CODE`.
- An export name, `<interface>_<function>`, is at most 32 bytes.

## local

A `local` interface is used on this machine only. Only `local` interfaces may use references, `data`, `channel`, `placement`, `badged`, `lends` and `installs`, since all of them name memory or capabilities of this machine.

## data

`data <bytes>;` declares the data area each client shares with the exporter. Kickstart maps it at the same address in both.

- The size is whole 4096-byte pages, at most 64 KiB.
- The area must be used: some function takes a reference or installs keys.

## channel

`channel <pages>;` declares an io-channel between each client and the exporter, for data that flows without calls.

- It has 1 to 16 data pages, plus one control page.
- Kickstart maps it right after the data area, at the same address in both.
- The client reaches it as `Bindings::channel`. The exporter finds it in its `ExportedArea` record.

## placement

`placement <slots>;` declares how many slots of the exporter's key table Kickstart reserves for each client, for lent keys.

- It has 1 to 8 slots: one for every key a client can have lent at the same time. Use `1` while a client calls from one Thread.
- It is required when any function has a `lends` clause.
- It is an error when no function has one.

## badged

`badged;` makes every function receive, as its first parameter, the badge of the Invocation key it was called through.

# Exceptions

An exception is declared with fields, possibly none. It travels in the call's result words.

```c
exception transfer_failed { card32 status; }
exception busy {}
```

An exception's fields take at most 5 words.

# Functions

```c
name(parameters) [lends (kind key)] [installs (interface)]
                 [returns (results)] [raises (exceptions)];
```

- A function with no parameters is written with an empty list: `reset();`.
- Results are named fields: `returns (card32 numerator, card32 denominator)`. Several results come back as a tuple, in declaration order.
- `raises` lists exceptions of the same interface. A function without `raises` cannot raise exceptions.

## Call limits

A call passes at most 6 argument words and answers with an outcome word plus 5 more.

- Parameters take at most 6 words together.
- Results take at most 5 words together.
- Larger values travel through a reference parameter.

## lends

`lends (kind name)` lends one key from the caller to the exporter for the duration of the call, through `Invocation.CallWithKey`.

- The key is not a parameter. The generated Rust passes it first, as a typed handle borrowed for the call: `KeyTableKey` for `key_table`, `FrameKey` for `frame`.
- `kind` is `key_table` or `frame`.
- A function lends at most one key.
- The interface must be `local` and declare `placement`.

```c
frames(card32 first_slot) lends (key_table into)
    returns (card32 installed)
    raises (not_configured, out_of_video_memory);
```

## installs

`installs (other_v1)` says that the function fills the lent key table with the Invocation keys of another `local` interface, one key per function.

The function itself must:

- lend a `key_table`;
- take a `card32 first_slot` parameter, the slot to start at.

The installed interface must:

- be found as `<name>.if` in the include directories the caller lists explicitly: `-I` for `meddler`, or `include` for the build helpers;
- be `local` and `badged;`, so its functions can tell the installed resources apart;
- have functions;
- declare the same data area size as the installing interface.

An interface cannot install its own keys.

The exporter creates the keys itself, from `<interface>_entries`. The clause generates no installing code. The installed interface's fingerprint is part of the installing interface's type code.

```c
open_pipe(card32 first_slot, card32 device_address, card32 endpoint, speed speed)
    lends (key_table into)
    installs (pipe_v1)
    raises (busy, not_permitted, controller_failed);
```

# Type code

Each interface has a type code: a 48-bit fingerprint of everything that defines its wire behaviour, in the top bits, with the low 16 bits zero. Any change to the interface, or to an interface it installs, changes the code.

# Imports: uses

`imports.if` lists the functions a component calls in other components, and how to find the instance that provides them.

```c
uses log_v1 via component log_server { flush }

uses usb_hcd_v1 via device compatible "brcm,bcm2708-usb" or component xhci
{
    reset_port, port_status, open_pipe
}
```

- `via device link, ...` follows the device tree from the component's own node. Each link is a property, holding the phandle of the next node. The first link may instead be `compatible "string"`: the one enabled node with that compatible string, for providers that no property leads to.
- `via component name` names the one loaded instance of manifest component `name` that exports the interface.
- `or` separates providers, which are tried in order. The first one that finds a loaded instance exporting the interface is used.

The checker requires that:

- each interface is used at most once per file;
- its `<name>.if` file is found;
- every listed function exists in it;
- a `compatible` link comes only first in a chain.

----
Not in the current language. These come from the earlier Meddler design and are absent from today's parser:

- the types `float`, `double`, `integer` and `cardinal`;
- `set`, `range`, `sequence`, `array` and `choice`;
- `extends`, qualified names (`a.b`) and cross-interface types;
- `in`/`out`/`inout` parameter directions;
- `idempotent` and `never returns`;
- numeric bases other than decimal.
