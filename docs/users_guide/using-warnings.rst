.. _options-sanity:

Warnings and sanity-checking
----------------------------

.. index::
   single: sanity-checking options
   single: warnings

GHC has a number of options that select which types of non-fatal error
messages, otherwise known as warnings, can be generated during compilation.
Some options control individual warnings and others control collections
of warnings.
Use ``-W⟨wflag⟩`` to turn on an individual warning or a collection, or use
``-Wno-⟨wflag⟩`` to turn it off.
Use ``-Werror`` to make all warnings into fatal errors, or ``-Werror=⟨wflag⟩`` to
make a specific warning into an error. Reverse this with ``-Wwarn`` to make all
warnings non-fatal, or ``-Wwarn=⟨wflag⟩`` to make a specific warning non-fatal.
Seventeen former warnings are plain errors in this compiler and have no
flag: an unused import (see :ref:`unused imports <unused-imports>`), a
dodgy import (see :ref:`dodgy imports <dodgy-imports>`), a dodgy export
(see :ref:`dodgy exports <dodgy-exports>`), a duplicate export (see
:ref:`duplicate exports <duplicate-exports>`), an operator
spelling that some extension reads as syntax (see
:ref:`operator whitespace <operator-whitespace-ext-conflict>`), an
unrecognised ``-W`` flag (see
:ref:`unrecognised warning flags <unrecognised-warning-flags>`), an
unused local binding (see
:ref:`unused local bindings <unused-local-binds>`), an unused pattern
variable (see :ref:`unused matches <unused-matches>`), an unused type
variable of an explicit ``forall`` (see
:ref:`unused foralls <unused-foralls>`), inaccessible code
(see :ref:`inaccessible code <inaccessible-code>`), a redundant
pattern match (see :ref:`overlapping patterns <overlapping-patterns>`),
a pattern binding that binds no variable (see
:ref:`unused pattern bindings <unused-pattern-binds>`), a pattern
match that can fail (see :ref:`incomplete patterns <incomplete-patterns>`),
a record construction that leaves a field out (see
:ref:`missing fields <missing-fields>`), an instance that leaves out a
method or an associated type (see :ref:`missing methods <missing-methods>`),
a record selector applied where it may fail (see
:ref:`incomplete record selectors <incomplete-record-selectors>`) and a
record update that may fail (see
:ref:`incomplete record updates <incomplete-record-updates>`).
A module that fails to compile still reports its warnings, beside the
errors; GHC used to drop them. One warning keeps its flag but is an
error unless told otherwise: :ghc-flag:`-Wunused-packages` is on and
fatal by default, ``-Wwarn=unused-packages`` (or a bare ``-Wwarn``)
makes it a warning and ``-Wno-unused-packages`` turns it off.

.. note::
   In GHC < 8 the syntax for ``-W⟨wflag⟩`` was ``-fwarn-⟨wflag⟩``
   (e.g. ``-fwarn-unused-do-bind``).
   This spelling is deprecated, but still accepted for backwards compatibility.
   Likewise, ``-Wno-⟨wflag⟩`` used to be ``fno-warn-⟨wflag⟩``
   (e.g. ``-fno-warn-unused-do-bind``).


Warning groups
==============

The following flags are simple ways to select standard "packages" of
warnings. They can be reversed using ``-Wno-⟨group⟩``, which has the same effect
as ``-Wno-...`` for every individual warning in the group.

.. ghc-flag:: -Wdefault
    :shortdesc: enable default flags
    :type: dynamic
    :reverse: -Wno-default
    :category:

    :since: 8.0

    By default, you get a standard set of warnings which are
    generally likely to indicate bugs in your program. These are:

    .. hlist::
        :columns: 3

        * :ghc-flag:`-Wwarnings-deprecations`
        * :ghc-flag:`-Wdeprecations`
        * :ghc-flag:`-Wdeprecated-flags`
        * :ghc-flag:`-Wunrecognised-pragmas`
        * :ghc-flag:`-Wderiving-defaults`
        * :ghc-flag:`-Woverflowed-literals`
        * :ghc-flag:`-Wempty-enumerations`
        * :ghc-flag:`-Wwrong-do-bind`
        * :ghc-flag:`-Wsimplifiable-class-constraints`
        * :ghc-flag:`-Wtyped-holes`
        * :ghc-flag:`-Wdeferred-type-errors`
        * :ghc-flag:`-Wpartial-type-signatures`
        * :ghc-flag:`-Wunsupported-calling-conventions`
        * :ghc-flag:`-Wdodgy-foreign-imports`
        * :ghc-flag:`-Winline-rule-shadowing`
        * :ghc-flag:`-Wunsupported-llvm-version`
        * :ghc-flag:`-Wmissed-extra-shared-lib`
        * :ghc-flag:`-Wtabs`
        * :ghc-flag:`-Wambiguous-fields`
        * :ghc-flag:`-Wunicode-bidirectional-format-characters`
        * :ghc-flag:`-Wgadt-mono-local-binds`
        * :ghc-flag:`-Wtype-equality-requires-operators`
        * :ghc-flag:`-Wtype-equality-out-of-scope`
        * :ghc-flag:`-Wbadly-levelled-types`
        * :ghc-flag:`-Winconsistent-flags`
        * :ghc-flag:`-Wnoncanonical-monoid-instances`
        * :ghc-flag:`-Wnoncanonical-monad-instances`
        * :ghc-flag:`-Wimplicit-rhs-quantification`
        * :ghc-flag:`-Wunusable-unpack-pragmas`
        * :ghc-flag:`-Wunused-packages`

.. ghc-flag:: -W
    :shortdesc: enable normal warnings
    :type: dynamic
    :reverse: -Wno-extra
    :category:

    Provides the standard warnings plus

    .. hlist::
        :columns: 3

        * :ghc-flag:`-Wunused-binds`
        * :ghc-flag:`-Wunbanged-strict-patterns`

.. ghc-flag:: -Wextra
    :shortdesc: alias for :ghc-flag:`-W`
    :type: dynamic
    :reverse: -Wno-extra

    Alias for :ghc-flag:`-W`

.. ghc-flag:: -Wall
    :shortdesc: enable almost all warnings (details in :ref:`options-sanity`)
    :type: dynamic
    :reverse: -Wno-all
    :category:

    Turns on all warning options that indicate potentially suspicious
    code. They include all  warnings in :ghc-flag:`-Wextra`, plus:

    .. hlist::
        :columns: 3

        * :ghc-flag:`-Whi-shadowing`
        * :ghc-flag:`-Wmissing-pattern-synonym-signatures`
        * :ghc-flag:`-Wmissing-signatures`
        * :ghc-flag:`-Wname-shadowing`
        * :ghc-flag:`-Worphans`
        * :ghc-flag:`-Wredundant-record-wildcards`
        * :ghc-flag:`-Wtrustworthy-safe`
        * :ghc-flag:`-Wtype-defaults`
        * :ghc-flag:`-Wunused-do-bind`
        * :ghc-flag:`-Wunused-record-wildcards`
        * :ghc-flag:`-Wincomplete-export-warnings`
        * :ghc-flag:`-Wderiving-typeable`

.. ghc-flag:: -Weverything
    :shortdesc: enable all warnings supported by GHC
    :type: dynamic
    :reverse: -w
    :category:

    :since: 8.0

    Turns on every single warning supported by the compiler.

.. ghc-flag:: -Wcompat
    :shortdesc: enable future compatibility warnings
        (details in :ref:`options-sanity`)
    :type: dynamic
    :reverse: -Wno-compat
    :category:

    :since: 8.0

    Turns on warnings that will be enabled by default in the future, but remain
    off in normal compilations for the time being. This allows library authors
    eager to make their code future compatible to adapt to new features before
    they even generate warnings.

    This currently enables:

    .. hlist::
        :columns: 3

        * :ghc-flag:`-Wpattern-namespace-specifier`

.. ghc-flag:: -w
    :shortdesc: disable all warnings
    :type: dynamic
    :category:

    Turns off all warnings, including the standard ones and those that
    :ghc-flag:`-Wall` doesn't enable.

.. ghc-flag:: -Wnot
    :shortdesc: *(deprecated)* Alias for :ghc-flag:`-w`
    :type: dynamic

    Deprecated alias for :ghc-flag:`-w`

When a warning is emitted, the specific warning flag which controls
it is shown, but the group can optionally be shown as well:

.. ghc-flag:: -fshow-warning-groups
    :shortdesc: show which group an emitted warning belongs to.
    :type: dynamic
    :reverse: -fno-show-warning-groups
    :category:

    :default: off

    When showing which flag controls a warning, also show the
    respective warning group flag(s) that warning is contained in.


Treating warnings as fatal errors
=================================

These options control which warnings are considered fatal and cause compilation
to abort.

.. ghc-flag:: -Werror
    :shortdesc: make warnings fatal
    :type: dynamic
    :reverse: -Wwarn
    :category:

    :since: 6.8 (``-Wwarn``)

    Makes any warning into a fatal error. Useful so that you don't miss
    warnings when doing batch compilation. To reverse ``-Werror`` and stop
    treating any warnings as errors use ``-Wwarn``, or use ``-Wwarn=⟨wflag⟩``
    to stop treating specific warnings as errors.

.. ghc-flag:: -Werror=⟨wflag⟩
    :shortdesc: make a specific warning fatal
    :type: dynamic
    :reverse: -Wwarn=⟨wflag⟩
    :category:
    :noindex:

    :implies: ``-W⟨wflag⟩``

    Makes a specific warning into a fatal error. The warning will be enabled if
    it hasn't been enabled yet. Can be reversed with ``-Wwarn=⟨wflag⟩``.

    ``-Werror=⟨group⟩`` has the same effect as ``-Werror=...`` for each warning
    flag in the group (for example, ``-Werror=compat`` will turn every warning
    in the :ghc-flag:`-Wcompat` group into a fatal error).

.. ghc-flag:: -Wwarn
    :shortdesc: make warnings non-fatal
    :type: dynamic
    :reverse: -Werror
    :category:

    Warnings are treated only as warnings, not as errors. This is the
    default, but can be useful to negate a :ghc-flag:`-Werror` flag.

.. ghc-flag:: -Wwarn=⟨wflag⟩
    :shortdesc: make a specific warning non-fatal
    :type: dynamic
    :reverse: -Werror=⟨wflag⟩
    :category:
    :noindex:

    Causes a specific warning to be treated as normal warning, not fatal error.

    Note that it doesn't fully negate the effects of ``-Werror=⟨wflag⟩`` - the
    warning will still be enabled.

    ``-Wwarn=⟨group⟩`` has the same effect as ``-Wwarn=...`` for each warning
    flag in the group (for example, ``-Wwarn=compat`` will mark every warning in
    the :ghc-flag:`-Wcompat` group as non-fatal).

.. ghc-flag:: -Wno-error=⟨wflag⟩
    :shortdesc: make a specific warning non-fatal
    :type: dynamic
    :reverse: -Werror=⟨wflag⟩
    :category:
    :noindex:

    Alternative spelling for ``-Wwarn=⟨wflag⟩``.


Individual warning options
==========================

The full set of warning options is described below. To turn off any
warning, simply give the corresponding ``-Wno-...`` option on the
command line. For backwards compatibility with GHC versions prior to 8.0,
all these warnings can still be controlled with ``-f(no-)warn-*`` instead
of ``-W(no-)*``.

.. _unrecognised-warning-flags:

.. index::
   single: unrecognised warning flags

A ``-W...`` flag the compiler does not recognise is an error, not a
warning, and there is no flag for it: ``-Wunrecognised-warning-flags`` and
its ``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist, and are
themselves rejected this way, on the command line, in a cabal file's
``ghc-options`` or in an ``OPTIONS_GHC`` pragma alike. A flag naming a
custom warning category (``-Wx-...``) is always recognised.

.. ghc-flag:: -Wcompat-unqualified-imports
    :shortdesc: *(deprecated)*
        Report unqualified imports of core libraries which are expected
        to cause compatibility problems in future releases.
    :type: dynamic
    :reverse: -Wno-compat-unqualified-imports
    :category:

    :since: 8.10

    This warning is deprecated. It no longer has any effect since GHC 9.12.

.. ghc-flag:: -Wprepositive-qualified-module
    :shortdesc: Report imports with a leading/prepositive "qualified"
    :type: dynamic
    :reverse: -Wno-prepositive-qualified-module
    :category:

    :since: 8.10

    Normally, imports are qualified prepositively: ``import qualified M``.
    By using :extension:`ImportQualifiedPost`, the qualified keyword can be used after the module name.
    Like so: ``import M qualified``. This will warn when the first, prepositive syntax is used.

.. ghc-flag:: -Wtyped-holes
    :shortdesc: Report warnings when :ref:`typed hole <typed-holes>` errors are
        :ref:`deferred until runtime <defer-type-errors>`. See
        :ghc-flag:`-fdefer-typed-holes`.
    :type: dynamic
    :reverse: -Wno-typed-holes
    :category:

    :since: 7.8

    :default: on

    Determines whether the compiler reports typed holes warnings. Has no
    effect unless typed holes errors are deferred until runtime. See
    :ref:`typed-holes` and :ref:`defer-type-errors`.

.. ghc-flag:: -Wdeferred-type-errors
    :shortdesc: Report warnings when :ref:`deferred type errors
        <defer-type-errors>` are enabled. This option is enabled by
        default. See :ghc-flag:`-fdefer-type-errors`.
    :type: dynamic
    :reverse: -Wno-deferred-type-errors
    :category:

    :since: 8.0

    :default: on

    Causes a warning to be reported when a type error is deferred until
    runtime. See :ref:`defer-type-errors`.

.. ghc-flag:: -Wdeferred-out-of-scope-variables
    :shortdesc: Report warnings when variable out-of-scope errors are
        :ref:`deferred until runtime <defer-type-errors>`.
        See :ghc-flag:`-fdefer-out-of-scope-variables`.
    :type: dynamic
    :reverse: -Wno-deferred-out-of-scope-variables
    :category:

    :since: 8.0

    Warn when a deferred out-of-scope variable is encountered.
    See :ref:`defer-type-errors`.

.. ghc-flag:: -Wpartial-type-signatures
    :shortdesc: warn about holes in partial type signatures when
        :extension:`PartialTypeSignatures` is enabled. Not applicable when
        :extension:`PartialTypeSignatures` is not enabled, in which case
        errors are generated for such holes.
    :type: dynamic
    :reverse: -Wno-partial-type-signatures
    :category:

    :since: 7.10

    :default: on

    Determines whether the compiler reports holes in partial type
    signatures as warnings. Has no effect unless
    :extension:`PartialTypeSignatures` is enabled, which controls whether
    errors should be generated for holes in types or not. See
    :ref:`partial-type-signatures`.

.. ghc-flag:: -fhelpful-errors
    :shortdesc: Make suggestions for mis-spelled names.
    :type: dynamic
    :reverse: -fno-helpful-errors
    :category:

    :since: 7.4

    :default: on

    When a name or package is not found in scope, make suggestions for
    the name or package you might have meant instead.

.. ghc-flag:: -Wunrecognised-pragmas
    :shortdesc: warn about uses of pragmas that GHC doesn't recognise
    :type: dynamic
    :reverse: -Wno-unrecognised-pragmas
    :category:

    :since: 6.10

    :default: on

    Causes a warning to be emitted when a pragma that GHC doesn't
    recognise is used. As well as pragmas that GHC itself uses, GHC also
    recognises pragmas known to be used by other tools, e.g.
    ``OPTIONS_HUGS`` and ``DERIVE``.

.. ghc-flag:: -Wmisplaced-pragmas
    :shortdesc: warn about uses of file header pragmas in the module body
    :type: dynamic
    :reverse: -Wno-misplaced-pragmas
    :category:

    :since: 9.4

    :default: on

    Warn when a pragma that should only appear in the header of a module,
    such as a `LANGUAGE` or `OPTIONS_GHC` pragma, appears in the body of
    the module instead.

.. ghc-flag:: -Wdeprecated-pragmas
    :shortdesc: warn about deprecated pragmas
    :type: dynamic
    :reverse: -Wno-deprecated-pragmas
    :category:

    :since: 9.14

    :default: on

    Emits a warning when using a deprecated form of a SPECIALISE pragma which
    uses multiple comma-separated type signatures (deprecated and scheduled
    to be removed in GHC 9.18).

.. ghc-flag:: -Wrule-lhs-equalities
    :shortdesc: warn about rules whose LHS contains equality constraints
    :type: dynamic
    :reverse: -Wno-rule-lhs-equalities
    :category:

    :since: 9.14

    :default: on

    When GHC encounters a RULE whose left-hand side gives rise to equality
    constraints that previous GHC versions (``<= 9.12``) accepted quantifying
    over, GHC will instead drop the rule and emit a warning message, with the
    warning message being controlled by this flag.

    This warning is intended to give visibility to the fact that the RULES that
    previous GHC versions generated in such circumstances could never fire.

.. ghc-flag:: -Wmissed-specialisations
    :shortdesc: warn when specialisation of an imported, overloaded function
        fails.
    :type: dynamic
    :reverse: -Wno-missed-specialisations
    :category:

    :since: 8.0

    :default: off

    Emits a warning if GHC cannot specialise an overloaded function, usually
    because the function needs an ``INLINABLE`` pragma. Reports when the
    situation arises during specialisation of an imported function.

    This form is intended to catch cases where an imported function
    that is marked as ``INLINABLE`` (presumably to enable specialisation)
    cannot be specialised as it calls other functions that are themselves not
    specialised.

    Note that this warning will not throw errors if used with
    :ghc-flag:`-Werror`.

.. ghc-flag:: -Wmissed-specializations
    :shortdesc: alias for :ghc-flag:`-Wmissed-specialisations`
    :type: dynamic
    :reverse: -Wno-missed-specializations

    Alias for :ghc-flag:`-Wmissed-specialisations`

.. ghc-flag:: -Wall-missed-specialisations
    :shortdesc: warn when specialisation of any overloaded function fails.
    :type: dynamic
    :reverse: -Wno-all-missed-specialisations
    :category:

    :since: 8.0

    :default: off

    Emits a warning if GHC cannot specialise an overloaded function, usually
    because the function needs an ``INLINABLE`` pragma. Reports
    all such situations.

    Note that this warning will not throw errors if used with
    :ghc-flag:`-Werror`.

.. ghc-flag:: -Wall-missed-specializations
    :shortdesc: alias for :ghc-flag:`-Wall-missed-specialisations`
    :type: dynamic
    :reverse: -Wno-all-missed-specializations

    Alias for :ghc-flag:`-Wall-missed-specialisations`

.. ghc-flag:: -Wuseless-specialisations
    :shortdesc: warn on useless SPECIALISE pragmas
    :type: dynamic
    :reverse: -Wno-useless-specialisations
    :category:

    :since: 9.14

    :default: on

    Emits a warning if GHC detects a useless SPECIALISE pragma, such as a
    SPECIALISE pragma on a non-overloaded function, for example
    ``{-# SPECIALISE id :: Int -> Int #-}``.

.. ghc-flag:: -Wuseless-specializations
    :shortdesc: alias for :ghc-flag:`-Wuseless-specialisations`
    :type: dynamic
    :reverse: -Wno-useless-specializations

    Alias for :ghc-flag:`-Wuseless-specialisations`

.. ghc-flag:: -Wextended-warnings
    :shortdesc: warn about uses of functions & types that have WARNING or
        DEPRECATED pragmas, across all categories
    :type: dynamic
    :reverse: -Wno-extended-warnings
    :category:

    :since: 9.8.1

    :default: on

    .. index::
       pair: deprecations; warnings

    Causes a warning to be emitted when a module, function or type with a
    ``WARNING`` or ``DEPRECATED`` pragma is used, regardless of the category
    which may be associated with the pragma. See
    :ref:`warning-deprecated-pragma` for more details on the pragmas.  This
    implies :ghc-flag:`-Wdeprecations` and all ``-Wx-⟨category⟩`` flags.

.. ghc-flag:: -Wx-⟨category⟩
    :shortdesc: warn about uses of functions & types that have WARNING pragmas
        with the given category
    :type: dynamic
    :reverse: -Wno-x-⟨category⟩
    :category:

    :since: 9.8.1

    :default: on

    .. index::
       pair: deprecations; warnings

    Causes a warning to be emitted when a module, function or type with a
    ``WARNING in "x-⟨category⟩"`` pragma is used. See
    :ref:`warning-deprecated-pragma` for more details on the pragmas.

.. ghc-flag:: -Wdeprecations
    :shortdesc: warn about uses of functions & types that have DEPRECATED pragmas,
        or WARNING pragmas with the ``deprecated`` category.
    :type: dynamic
    :reverse: -Wno-deprecations
    :category:

    :default: on

    .. index::
       pair: deprecations; warnings

    Causes a warning to be emitted when a module, function or type with
    ``DEPRECATED pragma``, or a ``WARNING`` pragma with the ``deprecated``
    category, is used. See :ref:`warning-deprecated-pragma` for more details on
    the pragmas.

.. ghc-flag:: -Wwarnings-deprecations
    :shortdesc: warn about uses of functions & types that have DEPRECATED pragmas,
        or WARNING pragmas with the ``deprecated`` category.
        Alias for :ghc-flag:`-Wdeprecations`.
    :type: dynamic
    :reverse: -Wno-warnings-deprecations
    :category:

    :since: 6.10

    :default: on

    .. index::
       pair: deprecations; warnings

    Causes a warning to be emitted when a module, function or type with
    ``DEPRECATED pragma``, or a ``WARNING`` pragma with the ``deprecated``
    category, is used. See :ref:`warning-deprecated-pragma` for more details on
    the pragmas. An alias for :ghc-flag:`-Wdeprecations`.

.. ghc-flag:: -Wnoncanonical-monad-instances
    :shortdesc: warn when ``Applicative`` or ``Monad`` instances have
        noncanonical definitions of ``return``, ``pure``, ``(>>)``,
        or ``(*>)``.
        See flag description in :ref:`options-sanity` for more details.
    :type: dynamic
    :reverse: -Wno-noncanonical-monad-instances
    :category:

    :since: 8.0

    :default: on

    Warn if noncanonical ``Applicative`` or ``Monad`` instances
    declarations are detected.

    When this warning is enabled, the following conditions are verified:

    In ``Monad`` instances declarations warn if any of the following
    conditions does not hold:

     * If ``return`` is defined it must be canonical (i.e. ``return = pure``).
     * If ``(>>)`` is defined it must be canonical (i.e. ``(>>) = (*>)``).

    Moreover, in ``Applicative`` instance declarations:

     * Warn if ``pure`` is defined backwards (i.e. ``pure = return``).
     * Warn if ``(*>)`` is defined backwards (i.e. ``(*>) = (>>)``).

.. ghc-flag:: -Wnoncanonical-monadfail-instances
    :shortdesc: *(deprecated)*
        warn when ``Monad`` or ``MonadFail`` instances have
        noncanonical definitions of ``fail``.
    :type: dynamic
    :reverse: -Wno-noncanonical-monadfail-instances
    :category:

    :since: 8.0

    This warning is deprecated. It no longer has any effect since GHC 8.8.
    It was used during the transition period of the MonadFail proposal,
    to detect when an instance of the ``Monad`` class was not defined
    via ``MonadFail``, or when a ``MonadFail`` instance was defined
    backwards, using the method in ``Monad``.

.. ghc-flag:: -Wnoncanonical-monoid-instances
    :shortdesc: warn when ``Semigroup`` or ``Monoid`` instances have
        noncanonical definitions of ``(<>)`` or ``mappend``.
        See flag description in :ref:`options-sanity` for more details.
    :type: dynamic
    :reverse: -Wno-noncanonical-monoid-instances
    :category:

    :since: 8.0

    :default: on

    Warn if noncanonical ``Semigroup`` or ``Monoid`` instances
    declarations are detected.

    When this warning is enabled, the following conditions are verified:

    In ``Monoid`` instances declarations warn if any of the following
    conditions does not hold:

     * If ``mappend`` is defined it must be canonical
       (i.e. ``mappend = (Data.Semigroup.<>)``).

    Moreover, in ``Semigroup`` instance declarations:

     * Warn if ``(<>)`` is defined backwards (i.e. ``(<>) = mappend``).

.. ghc-flag:: -Wmissing-monadfail-instances
    :shortdesc: *(deprecated)*
        Warn when a failable pattern is used in a do-block that does
        not have a ``MonadFail`` instance.
    :type: dynamic
    :reverse: -Wno-missing-monadfail-instances
    :category:

    :since: 8.0

    This warning is deprecated. It no longer has any effect since GHC 8.8.
    It was used during the transition period of the MonadFail proposal,
    to warn when a failable pattern is used in a do-block that does not have
    a ``MonadFail`` instance.

.. ghc-flag:: -Wsemigroup
    :shortdesc: *(deprecated)*
        Warn when a ``Monoid`` is not ``Semigroup``, and on non-``Semigroup``
        definitions of ``(<>)``
    :type: dynamic
    :reverse: -Wno-semigroup
    :category:

    :since: 8.0

    .. index::
       single: semigroup; warning

    This warning is deprecated. It no longer has any effect since GHC 9.8.
    It was used during the transition period of the semigroup proposal,
    to warn when an instance of ``Monoid`` was not an instance of ``Semigroup``,
    or when a custom local operator ``(<>)`` could clash with `(<>)`,
    now exported from ``Prelude``.

.. ghc-flag:: -Wdeprecated-flags
    :shortdesc: warn about uses of commandline flags that are deprecated
    :type: dynamic
    :reverse: -Wno-deprecated-flags
    :category:

    :since: 6.10

    :default: on

    .. index::
       single: deprecated flags

    Causes a warning to be emitted when a deprecated command-line flag
    is used.

.. ghc-flag:: -Wunsupported-calling-conventions
    :shortdesc: warn about use of an unsupported calling convention
    :type: dynamic
    :reverse: -Wno-unsupported-calling-conventions
    :category:

    :since: 7.6

    Causes a warning to be emitted for foreign declarations that use
    unsupported calling conventions. In particular, if the ``stdcall``
    calling convention is used then it will be treated as ``ccall``.

.. ghc-flag:: -Wdodgy-foreign-imports
    :shortdesc: warn about dodgy foreign imports
    :type: dynamic
    :reverse: -Wno-dodgy-foreign-imports
    :category:

    :since: 6.10

    Causes a warning to be emitted for foreign imports of the following
    form: ::

        foreign import "f" f :: FunPtr t

    on the grounds that it probably should be ::

        foreign import "&f" f :: FunPtr t

    The first form declares that ``f`` is a (pure) C function that takes
    no arguments and returns a pointer to a C function with type ``t``,
    whereas the second form declares that ``f`` itself is a C function
    with type ``t``. The first declaration is usually a mistake, and one
    that is hard to debug because it results in a crash, hence this
    warning.

.. _dodgy-exports:

.. index::
   single: dodgy exports
   single: exports, dodgy

An export item that cannot mean what it says is an error in this compiler,
not a warning, and there is no flag for it: ``-Wdodgy-exports`` and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist. The three
cases are:

-  A type or class ``T`` exported with all its children, i.e. ``T(..)``
   (or ``T(type ..)``, ``T(data ..)``), when ``T`` has none in scope: a
   type synonym, a type or data family, a class without methods, or a
   type whose constructors and fields are not in scope, so that the item
   exports nothing but ``T`` itself.

-  A ``module M`` item that exports nothing, because nothing is in scope
   both unqualified and as ``M.x``, as after ``import M ()`` or
   ``import qualified M``. A Backpack signature's ``module M`` item is not
   checked: it is a requirement the implementing module fills, as in
   ``signature A (module A, T)``.

-  A namespace wildcard, ``type ..`` or ``data ..``, that matches no name
   the module defines.

.. _dodgy-imports:

.. index::
   single: dodgy imports
   single: imports, dodgy

An import item that cannot mean what it says is an error in this compiler,
not a warning, and there is no flag for it: ``-Wdodgy-imports`` and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist. The two
cases are:

-  A datatype ``T`` imported with all constructors, i.e. ``T(..)``, when
   ``T`` has been exported abstractly, i.e. as ``T``, or is a type synonym,
   so that the item brings nothing but ``T`` itself into scope.

-  An ``import`` statement that hides an entity the module does not
   export (see :ref:`hiding-unexported`), or names a constructor, field or
   method that the hidden type or class does not have.

.. ghc-flag:: -Woverflowed-literals
    :shortdesc: warn about literals that will overflow their type
    :type: dynamic
    :reverse: -Wno-overflowed-literals
    :category:

    :since: 7.8

    Causes a warning to be emitted if a literal will overflow, e.g.
    ``300 :: Word8``.

.. ghc-flag:: -Wempty-enumerations
    :shortdesc: warn about enumerations that are empty
    :type: dynamic
    :reverse: -Wno-empty-enumerations
    :category:

    :since: 7.8

    Causes a warning to be emitted if an enumeration is empty, e.g.
    ``[5 .. 3]``.

.. ghc-flag:: -Wderiving-defaults
    :shortdesc: warn about default deriving when using both
        :extension:`DeriveAnyClass` and :extension:`GeneralizedNewtypeDeriving`
    :type: dynamic
    :reverse: -Wno-deriving-defaults
    :category:

    :since: 8.10

    Causes a warning when both :extension:`DeriveAnyClass` and
    :extension:`GeneralizedNewtypeDeriving` are enabled and no explicit
    deriving strategy is in use.  For example, this would result a
    warning: ::

        class C a
        newtype T a = MkT a deriving C

.. ghc-flag:: -Wduplicate-constraints
    :shortdesc: warn when a constraint appears duplicated in a type signature
    :type: dynamic
    :reverse: -Wno-duplicate-constraints
    :category:

    :since: 7.8

    .. index::
       single: duplicate constraints, warning

    Have the compiler warn about duplicate constraints in a type
    signature. For example ::

        f :: (Eq a, Show a, Eq a) => a -> a

    The warning will indicate the duplicated ``Eq a`` constraint.

    This option is now deprecated in favour of
    :ghc-flag:`-Wredundant-constraints`.

.. ghc-flag:: -Wredundant-constraints
    :shortdesc: Have the compiler warn about redundant constraints in type
        signatures.
    :type: dynamic
    :reverse: -Wno-redundant-constraints
    :category:

    :since: 8.0

    .. index::
       single: redundant constraints, warning

    Have the compiler warn about redundant constraints in a type
    signature. In particular:

    -  A redundant constraint within the type signature itself: ::

            f :: (Eq a, Ord a) => a -> a

       The warning will indicate the redundant ``Eq a`` constraint: it
       is subsumed by the ``Ord a`` constraint.

    -  A constraint in the type signature is not used in the code it
       covers: ::

            f :: Eq a => a -> a -> Bool
            f x y = True

       The warning will indicate the redundant ``Eq a`` constraint: : it
       is not used by the definition of ``f``.)

    Similar warnings are given for a redundant constraint in an instance
    declaration.

    When turning on, you can suppress it on a per-module basis with
    :ghc-flag:`-Wno-redundant-constraints <-Wredundant-constraints>`.
    Occasionally you may specifically want a function to have a more
    constrained signature than necessary, perhaps to leave yourself
    wiggle-room for changing the implementation without changing the
    API. In that case, you can suppress the warning on a per-function
    basis, using a call in a dead binding. For example: ::

        f :: Eq a => a -> a -> Bool
        f x y = True
        where
            _ = x == x  -- Suppress the redundant-constraint warning for (Eq a)

    Here the call to ``(==)`` makes GHC think that the ``(Eq a)``
    constraint is needed, so no warning is issued.

.. _duplicate-exports:

.. index::
   single: duplicate exports
   single: export lists, duplicates

An entity exported twice is an error in this compiler, not a warning, and
there is no flag for it: ``-Wduplicate-exports`` and its ``-Wno-``,
``-Werror=`` and ``-Wwarn=`` forms no longer exist. An export list does
not compile when it names an entity in two items explicitly (``f, f``;
``T(..), T(A)``; ``C(m), m``), or in one item alone and in another that
covers it (``fmap, Functor(..)``; ``module Data.Functor, fmap``), when it
names the same ``module M`` twice, a namespace wildcard ``type ..`` or
``data ..`` twice, or a named default declaration twice. The same entity
exported by two ``module`` items, or by a ``module`` item and a ``T(..)``
item, or as a class and as its associated type (``C(..), T(..)``), is
still accepted, as GHC accepted it: see ``Note [Exporting duplicate
declarations]`` in ``GHC.Tc.Gen.Export``.

.. ghc-flag:: -Whi-shadowing
    :shortdesc: *(deprecated)*
        warn when a ``.hi`` file in the current directory shadows a library
    :type: dynamic
    :reverse: -Wno-hi-shadowing
    :category:

    :since: at least 5.04, deprecated

    .. index::
       single: shadowing; interface files

    Causes the compiler to emit a warning when a module or interface
    file in the current directory is shadowing one with the same module
    name in a library or other directory.

    This flag was not implemented correctly and is now deprecated.
    It will be removed in a later version of GHC.

.. ghc-flag:: -Widentities
    :shortdesc: warn about uses of Prelude numeric conversions that are probably
        the identity (and hence could be omitted)
    :type: dynamic
    :reverse: -Wno-identities
    :category:

    :since: 7.2

    Causes the compiler to emit a warning when a Prelude numeric
    conversion converts a type ``T`` to the same type ``T``; such calls are
    probably no-ops and can be omitted. The functions checked for are:
    ``toInteger``, ``toRational``, ``fromIntegral``, and ``realToFrac``.

.. ghc-flag:: -Wimplicit-kind-vars
    :shortdesc: *(deprecated)* warn when kind variables are
        implicitly quantified over.
    :type: dynamic
    :reverse: -Wno-implicit-kind-vars
    :category:

    :since: 8.6

    This warning is deprecated. It no longer has any effect since GHC 8.10.
    It was used to detect if a kind variable is not explicitly quantified
    over. For instance, the following would produce a warning: ::

        f :: forall (a :: k). Proxy a

    This is now an error and can be fixed by explicitly quantifying
    over ``k``: ::

        f :: forall k (a :: k). Proxy a

    or ::

        f :: forall {k} (a :: k). Proxy a

.. ghc-flag:: -Wimplicit-lift
    :shortdesc: warn about implicit ``lift`` in Template Haskell quotes
    :type: dynamic
    :reverse: -Wno-implicit-lift
    :category: warnings

    :since: 9.2

    Template Haskell quotes referring to local variables bound outside
    of the quote are implicitly converted to use ``lift``. For example,
    ``f x = [| reverse x |]`` becomes ``f x = [| reverse $(lift x) |])``.
    This flag issues a warning for every such implicit addition of ``lift``.
    This can be useful when debugging more complex staged programs,
    where an implicit ``lift`` can accidentally conceal a variable
    used at a wrong stage.

.. _incomplete-patterns:

.. index::
   single: incomplete patterns, error
   single: patterns, incomplete

A pattern match that can fail at runtime is an error in this compiler,
not a warning, and there is no flag for it: ``-Wincomplete-patterns``
and its ``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist.
The function ``g`` below would fail when applied to a non-empty list,
so the module does not compile: ::

    g [] = 2

The error covers every construct that matches a pattern: the equations
of a function, a ``case`` expression, ``\case`` and ``\cases`` and a
multi-way if, the guards of a pattern binding, and the constructs with
a single pattern, a lambda, a pattern binding and a lazy pattern, which
``-Wincomplete-uni-patterns`` used to warn about; that flag and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist either.
A record update that can fail is an error too (see
:ref:`incomplete record updates <incomplete-record-updates>`). A match
that is complete only by an invariant the compiler cannot see gets a
final alternative that
calls ``error``, or a ``COMPLETE`` pragma (see :ref:`complete-pragma`)
when pattern synonyms cover the type; a pattern binding or a lambda
whose pattern can fail is written as a ``case`` with such an
alternative: ::

    k = case f y of { Just k -> k; _ -> error "no k" }
    h = \case { [] -> 2; _ -> error "h: unexpected value" }


.. ghc-flag:: -fmax-pmcheck-models=⟨n⟩
    :shortdesc: soft limit on the number of parallel models the pattern match
        checker should check a pattern match clause against
    :type: dynamic
    :category:

    :since: 8.10

    :default: 10000

    The pattern match checker works by assigning symbolic values to each
    pattern. We call each such assignment a 'model'. Now, each pattern match
    clause leads to potentially multiple splits of that model, encoding
    different ways for the pattern match to fail. For example, when matching
    ``x`` against ``Just 4``, we split each incoming matching model into two
    uncovered sub-models: One where ``x`` is ``Nothing`` and one where ``x`` is
    ``Just y`` but ``y`` is not ``4``.

    This can be exponential in the arity of the pattern and in the number of
    guards in some cases. The :ghc-flag:`-fmax-pmcheck-models=⟨n⟩` limit bounds
    the number of models a clause may leave. A match that needs more is an
    error with no flag, GHC-61505, which names the flag, and the module stops
    there: the checker never continues with the original, unrefined model, as
    GHC did, since that could report a match as non-exhaustive that is not, or
    miss a redundant clause, each an error in this compiler. Raise the limit
    for that module, or simplify the match.

.. _incomplete-record-updates:

.. index::
   single: incomplete record updates, error
   single: record updates, incomplete

A record update that can fail at runtime is an error in this compiler,
not a warning, and there is no flag for it:
``-Wincomplete-record-updates`` and its ``-Wno-``, ``-Werror=`` and
``-Wwarn=`` forms no longer exist. The function ``f`` below would fail
when applied to ``Bar``, so the module does not compile: ::

    data Foo = Foo { x :: Int }
             | Bar

    f :: Foo -> Foo
    f foo = foo { x = 6 }

An update after a match that rules the other constructors out is
accepted, as is one through a pattern synonym that a ``COMPLETE`` pragma
(see :ref:`complete-pragma`) says covers the type: ::

    f :: Foo -> Foo
    f foo@Foo{} = foo { x = 6 }
    f Bar       = Bar

    g :: Foo -> Foo
    g foo = case foo of
      Bar -> error "g: Bar has no x"
      _   -> foo { x = 6 }

.. _incomplete-record-selectors:

.. index::
    single: incomplete record selectors
    single: record selectors, incomplete

A record selector applied where it may fail is an error in this
compiler, not a warning, and there is no flag for it:
``-Wincomplete-record-selectors`` and its ``-Wno-``, ``-Werror=`` and
``-Wwarn=`` forms no longer exist. The selector of a field that not every
constructor of its type has fails at run time on the other constructors;
an application of it that the pattern-match checker cannot prove safe
stops the module, as does a ``HasField`` constraint (``getField @"x"``,
``r.x``) solved for such a field, and a selector passed as a function
rather than applied. For example ::

    data T = T1 | T2 { x :: Int }

    f :: T -> Int
    f a = x a -- error: `f T1` would fail

    g1 :: HasField "x" t Int => t -> Int
    g1 a = 1 + getField @"x" a

    g2 :: T -> Int
    g2 a = g1 a + 2 -- error: `g2 T1` would fail as well

The checker takes earlier pattern matches into account, so a use the
program has already guarded is accepted ::

    d :: T -> Int
    d T1 = 0
    d a = x a -- accepted: `a` cannot be `T1`

as is a use at a type whose constructors all have the field (a GADT
whose other constructors have a different result type). The fix is such
a match, or a ``case`` on the constructors that have the field with an
alternative that calls ``error``, which is what the selector did.

.. ghc-flag:: -Wmissing-deriving-strategies
    :shortdesc: warn when deriving without mentioning a deriving strategy
    :type: dynamic
    :reverse: -Wno-missing-deriving-strategies
    :category:

    :since: 8.8.1
    :default: off

    The datatype below derives the ``Eq`` typeclass, but doesn't specify a
    strategy. When :ghc-flag:`-Wmissing-deriving-strategies` is enabled,
    the compiler will emit a warning about this. ::

        data Foo a = Foo a
          deriving (Eq)

    The compiler will warn here that the deriving clause doesn't specify a
    strategy. The suggested fix will show which deriving strategies were
    assumed.

    If the warning is enabled, but :extension:`DerivingStrategies` is not
    enabled, the compiler will suggest turning on the
    :extension:`DerivingStrategies` extension.

.. _missing-fields:

.. index::
   single: missing fields
   single: fields, missing

A record construction that leaves a field uninitialised is an error in
this compiler, not a warning, and there is no flag for it:
``-Wmissing-fields`` and its ``-Wno-``, ``-Werror=`` and ``-Wwarn=``
forms no longer exist. ``C { f = e }`` must give every field of ``C``,
``C {..}`` under :extension:`RecordWildCards` must have every field in
scope, and ``C {}`` is accepted only for a constructor with no fields;
omitting a strict field was always an error. GHC filled a missing lazy
field with a thunk that raised ``RecConError`` when forced; a field the
program never forces is written out as ``error "..."``, which is what it
was.

.. ghc-flag:: -Wmissing-export-lists
    :shortdesc: warn when a module declaration does not explicitly list all
        exports
    :type: dynamic
    :reverse: -Wno-missing-export-lists
    :category:

    :since: 8.4

    .. index::
       single: missing export lists, warning
       single: export lists, missing

    This flag warns if you declare a module without declaring an explicit
    export list. For example ::

        module M where

          p x = x

    The :ghc-flag:`-Wmissing-export-lists` flag will warn that ``M`` does not
    declare an export list. Declaring an explicit export list for ``M`` enables
    GHC dead code analysis, prevents accidental export of names and can ease
    optimizations like inlining.

.. ghc-flag:: -Wmissing-import-lists
    :shortdesc: warn when an import declaration does not explicitly list all the
        names brought into scope
    :type: dynamic
    :reverse: -Wno-missing-import-lists
    :category:

    :since: 7.0

    .. index::
       single: missing import lists, warning
       single: import lists, missing

    This flag warns if you use an unqualified ``import`` declaration
    that does not explicitly list the entities brought into scope. For
    example ::

        module M where
          import X( f )
          import Y
          import qualified Z
          p x = f x x

    The :ghc-flag:`-Wmissing-import-lists` flag will warn about the import of
    ``Y`` but not ``X`` If module ``Y`` is later changed to export (say) ``f``,
    then the reference to ``f`` in ``M`` will become ambiguous. No warning is
    produced for the import of ``Z`` because extending ``Z``\'s exports would be
    unlikely to produce ambiguity in ``M``.

.. _missing-methods:

.. index::
   single: missing methods
   single: methods, missing

An instance declaration that leaves out a method of the class's minimal
complete definition, or an associated type that has no default, is an
error in this compiler, not a warning, and there is no flag for it:
``-Wmissing-methods`` and its ``-Wno-``, ``-Werror=`` and ``-Wwarn=``
forms no longer exist. The minimal complete definition is every method
without a default, or what the class's ``MINIMAL`` pragma names (see
:ref:`minimal-pragma`). GHC filled a missing method with a thunk that
raised ``NoMethodError`` when called; a method the program never calls
is written out as ``error "..."``, which is what it was. Two kinds of
instance are exempt, since neither can be used without a type error:
one whose context has an ``Unsatisfiable`` constraint, whose methods
are that constraint's error, and one whose context has a ``TypeError``
constraint. An instance in an ``hs-boot`` file or a Backpack signature
defines no methods and is not checked. A ``MINIMAL`` pragma that does
not name a method without a default still warns on the class
declaration (GHC-13511, no flag), and a call to such a method is still
``NoMethodError`` at run time.

.. ghc-flag:: -Wmissing-signatures
    :shortdesc: warn about top-level functions without signatures
    :type: dynamic
    :reverse: -Wno-missing-signatures
    :category:

    :since: at least 5.04

    :default: off

    .. index::
       single: type signatures, missing

    If you would like GHC to check that every top-level function/value
    has a type signature, use the :ghc-flag:`-Wmissing-signatures` option.
    As part of the warning GHC also reports the inferred type.

.. ghc-flag:: -Wmissing-exported-sigs
    :shortdesc: *(deprecated)*
        warn about top-level functions without signatures, only if they
        are exported. takes precedence over -Wmissing-signatures
    :type: dynamic
    :reverse: -Wno-missing-exported-sigs
    :category:

    :since: 7.10

    .. index::
       single: type signatures, missing

    This option is now deprecated in favour of
    :ghc-flag:`-Wmissing-exported-signatures`.

.. ghc-flag:: -Wmissing-exported-signatures
    :shortdesc: warn about top-level functions without signatures, only if they
        are exported
    :type: dynamic
    :reverse: -Wno-missing-exported-signatures
    :category:

    :since: 8.0

    :default: off

    .. index::
       single: type signatures, missing

    If you would like GHC to check that every exported top-level
    function/value has a type signature, but not check unexported
    values, use the :ghc-flag:`-Wmissing-exported-signatures`
    option. If this option is used in conjunction with
    :ghc-flag:`-Wmissing-signatures` then every top-level function/value
    must have a type signature. As part of the warning GHC also
    reports the inferred type.

.. ghc-flag:: -Wmissing-local-sigs
    :shortdesc: *(deprecated)*
        warn about polymorphic local bindings without signatures
    :type: dynamic
    :reverse: -Wno-missing-local-sigs
    :category:

    :since: 7.0

    .. index::
       single: type signatures, missing

    This option is now deprecated in favour of
    :ghc-flag:`-Wmissing-local-signatures`.

.. ghc-flag:: -Wmissing-local-signatures
    :shortdesc: warn about polymorphic local bindings without signatures
    :type: dynamic
    :reverse: -Wno-missing-local-signatures
    :category:

    :since: 8.0

    .. index::
       single: type signatures, missing

    If you use the :ghc-flag:`-Wmissing-local-signatures` flag GHC
    will warn you about any polymorphic local bindings. As part of the
    warning GHC also reports the inferred type. The option is off by
    default.

.. ghc-flag:: -Wmissing-pattern-synonym-signatures
    :shortdesc: warn when pattern synonyms do not have type signatures
    :type: dynamic
    :reverse: -Wno-missing-pattern-synonym-signatures
    :category:

    :since: 8.0

    :default: off

    .. index::
         single: type signatures, missing, pattern synonyms

    If you would like GHC to check that every pattern synonym has a
    type signature, use the
    :ghc-flag:`-Wmissing-pattern-synonym-signatures` option. If this
    option is used in conjunction with
    :ghc-flag:`-Wmissing-exported-signatures` then only exported pattern
    synonyms must have a type signature. GHC also reports the inferred
    type.

.. ghc-flag:: -Wmissing-kind-signatures
    :shortdesc: warn when type declarations don't have kind signatures
    :type: dynamic
    :reverse: -Wno-missing-kind-signatures
    :category:

    :since: 9.2
    :default: off

    .. index::
         single: kind signatures, missing

    If you would like GHC to check that every data, type family,
    type-class definition has a :ref:`standalone kind signature <standalone-kind-signatures>`, use the
    :ghc-flag:`-Wmissing-kind-signatures` option.

    Note that :ghc-flag:`-Wmissing-kind-signatures` does not warn about
    associated type families, as GHC considers an associated type family
    declaration to have a complete kind if its enclosing class has a
    standalone kind signature. Therefore, giving the parent class a
    standalone kind signature is sufficient to fix the warning for the
    class's associated type families as well.

.. ghc-flag:: -Wmissing-poly-kind-signatures
    :shortdesc: warn when inferred polykinded type or class declaration don't have kind signatures
    :type: dynamic
    :reverse: -Wno-missing-poly-kind-signatures
    :category:

    :since: 9.8
    :default: off

    .. index::
         single: kind signatures, missing

    This is a restricted version of :ghc-flag:`-Wmissing-kind-signatures`.

    It warns when a declaration defines a type constructor that lacks a :ref:`standalone kind signature <standalone-kind-signatures>`
    and whose inferred kind is polymorphic.  For example ::

        data T a = MkT (a -> Int)    -- T :: Type -> Type
                                     -- Not polymorphic, hence no warning
        data W f a = MkW (f a)       -- W :: forall k. (k->Type) -> k -> Type
                                     -- Polymorphic, hence warning!

    It is useful to catch accidentally polykinded types, or to make that polymorphism explicit,
    without requiring a kind signature for every type.

.. ghc-flag:: -Wmissing-exported-pattern-synonym-signatures
    :shortdesc: warn about pattern synonyms without signatures, only if they
        are exported
    :type: dynamic
    :reverse: -Wno-missing-exported-pattern-synonym-signatures
    :category:

    :default: off

    .. index::
       single: type signatures, missing, pattern synonyms

    If you would like GHC to check that every exported pattern synonym has a
    type signature, but not check unexported pattern synonyms, use the
    :ghc-flag:`-Wmissing-exported-pattern-synonym-signatures` option. If this
    option is used in conjunction with
    :ghc-flag:`-Wmissing-pattern-synonym-signatures` then every pattern synonym
    must have a type signature. As part of the warning GHC also reports the
    inferred type.

.. ghc-flag:: -Wname-shadowing
    :shortdesc: warn when names are shadowed
    :type: dynamic
    :reverse: -Wno-name-shadowing
    :category:

    :since: at least 5.04

    .. index::
       single: shadowing, warning

    This option causes a warning to be emitted whenever an inner-scope
    value has the same name as an outer-scope value, i.e. the inner
    value shadows the outer one. This can catch typographical errors
    that turn into hard-to-find bugs, e.g., in the inadvertent capture
    of what would be a recursive call in
    ``f = ... let f = id in ... f ...``.

    The warning is suppressed for names beginning with an underscore.
    For example ::

        f x = do { _ignore <- this; _ignore <- that; return (the other) }

.. ghc-flag:: -Worphans
    :shortdesc: warn when the module contains :ref:`orphan instance declarations
        or rewrite rules <orphan-modules>`
    :type: dynamic
    :reverse: -Wno-orphans
    :category:

    :since: 6.4

    .. index::
       single: orphan instances, warning
       single: orphan rules, warning

    These flags cause a warning to be emitted whenever the module
    contains an "orphan" instance declaration or rewrite rule. An
    instance declaration is an orphan if it appears in a module in which
    neither the class nor the type being instanced are declared in the
    same module. A rule is an orphan if it is a rule for a function
    declared in another module. A module containing any orphans is
    called an orphan module.

    The trouble with orphans is that GHC must pro-actively read the
    interface files for all orphan modules, just in case their instances
    or rules play a role, whether or not the module's interface would
    otherwise be of any use. See :ref:`orphan-modules` for details.

    The flag :ghc-flag:`-Worphans` warns about user-written orphan rules or
    instances.

.. _overlapping-patterns:

.. index::
   single: overlapping patterns
   single: patterns, overlapping

A redundant pattern match is an error in this compiler, not a warning,
and there is no flag for it: ``-Woverlapping-patterns`` and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist. A clause
that earlier clauses make unreachable, or a right-hand side the checker
proves inaccessible, stops the module, e.g., ::

    f :: String -> Int
    f []     = 0
    f (_:xs) = 1
    f "2"    = 2

where the last pattern match in ``f`` won't ever be reached, as the
second pattern overlaps it. The checker runs on every module, under
``-w`` too, and a match that needs more models than
:ghc-flag:`-fmax-pmcheck-models=⟨n⟩` allows is an error rather than checked
imprecisely.

If the programmer is dead set on keeping a redundant clause, for example
to prevent bitrot, they can make use of a guard scrutinising
``GHC.Exts.considerAccessible`` to prevent the checker from flagging the
parent clause as redundant: ::

    g :: String -> Int
    g []                       = 0
    g (_:xs)                   = 1
    g "2" | considerAccessible = 2 -- No error!

Note that ``considerAccessible`` should come as the last statement of
the guard in order not to impact the results of the checker. E.g., if
you write ::

    h :: Bool -> Int
    h x = case (x, x) of
      (True,  True)  -> 1
      (False, False) -> 2
      (True,  False) | considerAccessible, False <- x -> 3

The pattern-match checker takes you by your word, will conclude that
``False <- x`` might fail and warn that the pattern-match is
inexhaustive. Put ``considerAccessible`` last to avoid such confusions.

Note that due to technical limitations, ``considerAccessible`` does not
make inaccessible code acceptable: that is an error (see
:ref:`inaccessible code <inaccessible-code>`).

.. _inaccessible-code:

.. index::
   single: inaccessible code
   single: inaccessible

Code that types make inaccessible is an error in this compiler, not a
warning, and there is no flag for it: ``-Winaccessible-code`` and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist. A pattern
match whose constructor brings a contradiction into scope, which
generally requires GADTs or similar extensions, and an equation of a
closed type family that earlier equations overlap, stop the module.
Derived instances are exempt, since deriving ``Eq`` or ``Ord`` for a GADT
produces such branches by construction; ``-fdefer-type-errors`` does not
defer the error, and ``considerAccessible`` does not silence it.

Take, for example, the following program ::

    {-# LANGUAGE GADTs #-}

    data Foo a where
     Foo1 :: Foo Char
     Foo2 :: Foo Int

    data TyEquality a b where
            Refl :: TyEquality a a

    checkTEQ :: Foo t -> Foo u -> Maybe (TyEquality t u)
    checkTEQ x y = error "unimportant"

    step2 :: Bool
    step2 = case checkTEQ Foo1 Foo2 of
             Just Refl -> True -- Inaccessible code
             Nothing -> False

The ``Just Refl`` case in ``step2`` is inaccessible, because in order for
``checkTEQ`` to be able to produce a ``Just``, ``t ~ u`` must hold, but
since we're passing ``Foo1`` and ``Foo2`` here, it follows that ``t ~
Char``, and ``u ~ Int``, and thus ``t ~ u`` cannot hold.

.. ghc-flag:: -Wsimplifiable-class-constraints
    :shortdesc: Warn about class constraints in a type signature that can
        be simplified using a top-level instance declaration.
    :type: dynamic
    :reverse: -Wno-simplifiable-class-constraints
    :category:

    :since: 8.2
    :default: on

    .. index::
       single: simplifiable class constraints, warning

    Warn about class constraints in a type signature that can be simplified
    using a top-level instance declaration.  For example: ::

       f :: Eq [a] => a -> a

    Here the ``Eq [a]`` in the signature overlaps with the top-level
    instance for ``Eq [a]``.  GHC goes to some efforts to use the former,
    but if it should use the latter, it would then have an
    insoluble ``Eq a`` constraint.  Best avoided by instead writing: ::

       f :: Eq a => a -> a

.. ghc-flag:: -Wtabs
    :shortdesc: warn if there are tabs in the source file
    :type: dynamic
    :reverse: -Wno-tabs
    :category:

    :since: 6.8

    .. index::
       single: tabs, warning

    Have the compiler warn if there are tabs in your source file.

.. ghc-flag:: -Wtype-defaults
    :shortdesc: warn when defaulting happens
    :type: dynamic
    :reverse: -Wno-type-defaults
    :category:

    :since: at least 5.04

    :default: off

    .. index::
       single: defaulting mechanism, warning

    Have the compiler warn/inform you where in your source the Haskell
    defaulting mechanism for numeric types kicks in. This is useful
    information when converting code from a context that assumed one
    default into one with another, e.g., the ‘default default’ for
    Haskell 1.4 caused the otherwise unconstrained value ``1`` to be
    given the type ``Int``, whereas Haskell 98 and later defaults it to
    ``Integer``. This may lead to differences in performance and
    behaviour, hence the usefulness of being non-silent about this.

.. ghc-flag:: -Wunsupported-llvm-version
    :shortdesc: Warn when using :ghc-flag:`-fllvm` with an unsupported
        version of LLVM.
    :type: dynamic
    :reverse: -Wno-unsupported-llvm-version
    :category:

    :since: 7.8

    Warn when using :ghc-flag:`-fllvm` with an unsupported version of LLVM.

.. ghc-flag:: -Wmissed-extra-shared-lib
    :shortdesc: Warn when GHCi can't load a shared lib.
    :type: dynamic
    :reverse: -Wno-missed-extra-shared-lib
    :category:

    :since: 8.8

    Warn when GHCi can't load a shared lib it deduced it should load
    when loading a package and analyzing the extra-libraries stanza
    of the target package description.

.. ghc-flag:: -Wunticked-promoted-constructors
    :shortdesc: warn if promoted constructors are not ticked
    :type: dynamic
    :reverse: -Wno-unticked-promoted-constructors
    :category:

    :since: 7.10

    .. index::
       single: promoted constructor, warning

    Warn if a promoted data constructor is used without a tick preceding
    its name.

    For example: ::

        data Nat = Succ Nat | Zero

        data Vec n s where
          Nil  :: Vec Zero a
          Cons :: a -> Vec n a -> Vec (Succ n) a

    Will raise two warnings because ``Zero`` and ``Succ`` are not
    written as ``'Zero`` and ``'Succ``.

    This also applies to list literals since 9.4. For example: ::

      type L = [Int, Char, Bool]

    will raise a warning, because ``[Int, Char, Bool]`` is a promoted list
    which lacks a tick.

.. ghc-flag:: -Wunused-binds
    :shortdesc: warn about bindings that are unused. Alias for
        :ghc-flag:`-Wunused-top-binds`
    :type: dynamic
    :reverse: -Wno-unused-binds
    :category:

    :since: at least 5.04

    .. index::
       single: unused binds, warning
       single: binds, unused

    Report any function definitions which are unused. An alias for
    :ghc-flag:`-Wunused-top-binds`; an unused local binding and a pattern
    binding that binds no variable are errors with no flag in this
    compiler.

.. ghc-flag:: -Wunused-top-binds
    :shortdesc: warn about top-level bindings that are unused
    :type: dynamic
    :reverse: -Wno-unused-top-binds
    :category:

    :since: 8.0

    .. index::
       single: unused binds, warning
       single: binds, unused

    Report any function definitions which are unused.

    More precisely, warn if a binding brings into scope a variable that
    is not used, except if the variable's name starts with an
    underscore. The "starts-with-underscore" condition provides a way to
    selectively disable the warning.

    A variable is regarded as "used" if

    -  It is exported, or

    -  It appears in the right hand side of a binding that binds at
       least one used variable that is used

    For example: ::

        module A (f) where
        f = let (p,q) = rhs1 in t p  -- No warning: q is unused, but is locally bound
        t = rhs3                     -- No warning: f is used, and hence so is t
        g = h x                      -- Warning: g unused
        h = rhs2                     -- Warning: h is only used in the
                                     -- right-hand side of another unused binding
        _w = True                    -- No warning: _w starts with an underscore

.. _unused-pattern-binds:

.. index::
   single: unused binds, warning
   single: binds, unused

A pattern binding that binds no variables at all is an error in this
compiler, not a warning, and there is no flag for it:
``-Wunused-pattern-binds`` and its ``-Wno-``, ``-Werror=`` and
``-Wwarn=`` forms no longer exist. The exceptions are a lone wild-card
pattern, a banged pattern, and any pattern but a lazy one under
:extension:`Strict`, which bangs it. For example: ::

    Just _ = rhs3    -- Error: unused pattern binding
    (_, _) = rhs4    -- Error: unused pattern binding
    _  = rhs3        -- No error: lone wild-card pattern
    !() = rhs4       -- No error: banged pattern; behaves like seq

In general a lazy pattern binding ``p = e`` is a no-op if ``p`` does not
bind any variables, whatever the type of ``p``. The motivation for
allowing lone wild-card patterns is they are not very different from
``_v = rhs3``, which elicits no error; and they can be useful to add a
type constraint, e.g. ``_ = x::Int``. A banged pattern (see
:ref:`bang-patterns`) is *not* a no-op, because it forces evaluation,
and is useful as an alternative to ``seq``.

.. _unused-local-binds:

.. index::
   single: unused local bindings
   single: binds, unused

A local binding that nothing uses is an error in this compiler, not a
warning, and there is no flag for it: ``-Wunused-local-binds`` and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist, and
``-Wunused-binds`` means the top-level and pattern flags alone. A let- or
where-bound function or variable, or a variable of a local pattern
binding, that nothing uses stops the module. A name beginning with an
underscore is never reported, which is the way to keep such a binding; at
the GHCi prompt a statement's binders count as used.

.. _unused-imports:

.. index::
   single: unused imports
   single: imports, unused

An import the module makes no use of is an error in this compiler, not a
warning, and there is no flag for it: ``-Wunused-imports`` and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist. A module
that imports a module and uses nothing from it, or lists a name in an
import list and uses nothing of it, does not compile; a ``{-# SOURCE #-}``
import that no import cycle requires draws a warning no flag turns off.
The form ``import M()``
is never reported, because it is a useful idiom for importing instance
declarations, which are anonymous in Haskell, and neither is
``import Prelude hiding (...)``. ``-ddump-minimal-imports`` (see
:ref:`hi-options`) writes the import lists a module needs.

.. _unused-matches:

.. index::
   single: unused matches
   single: matches, unused

A variable bound by a term-level pattern that nothing uses is an error in
this compiler, not a warning, and there is no flag for it:
``-Wunused-matches`` and its ``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms
no longer exist, and ``-W`` no longer lists it. A variable of a function
equation, a lambda, a case alternative, a ``do`` bind or a pattern
signature that the right-hand side does not use stops the module, under
``-w`` too; ``f x y = []`` reports ``x`` and ``y``. A name beginning with
an underscore is never reported, which is the way to keep such a
variable: ::

    f _x = True

Exempt are a bind statement at the GHCi prompt, a pattern quotation
(``[p| ... |]``, which has no right-hand side), the fields a record
wildcard ``{..}`` brings into scope, and the code of a derived instance.
Variables that arise from type-level patterns, as found in type family
and data family instances, are not reported here; see
:ghc-flag:`-Wunused-type-patterns`.

.. ghc-flag:: -Wunused-do-bind
    :shortdesc: warn about do bindings that appear to throw away values of types
        other than ``()``
    :type: dynamic
    :reverse: -Wno-unused-do-bind
    :category:

    :since: 6.12

    .. index::
       single: unused do binding, warning
       single: do binding, unused

    Report expressions occurring in ``do`` blocks that
    appear to silently throw information away. For instance
    ``do { mapM popInt xs ; return 10 }`` would report the first
    statement in the ``do`` block as suspicious, as it has the type
    ``StackM [Int]`` and not ``StackM ()``, but that ``[Int]`` value is
    not bound to anything. The warning is suppressed by explicitly
    mentioning in the source code that your program is throwing
    something away: ::

        do { _ <- mapM popInt xs ; return 10 }

    Of course, in this particular situation you can do even better: ::

        do { mapM_ popInt xs ; return 10 }

.. ghc-flag:: -Wunused-type-patterns
    :shortdesc: warn about unused type variables which arise from patterns in
        in type family and data family instances
    :type: dynamic
    :reverse: -Wno-unused-type-patterns
    :category:

    :since: 8.0

    .. index::
       single: unused type patterns, warning
       single: type patterns, unused

    Report all unused implicitly bound type variables which arise from
    patterns in type family and data family instances. For instance: ::

        type instance F x y = []

    would report ``x`` and ``y`` as unused on the right hand side. The warning
    is suppressed if the type variable name begins with an underscore, like
    so: ::

        type instance F _x _y = []

    Explicitly quantified type variables may also be identified as unused.
    For instance: ::

        type instance forall x y. F x y = []

    would still report ``x`` and ``y`` as unused on the right hand side

    :ghc-flag:`-Wunused-type-patterns` is not implied by :ghc-flag:`-Wall`,
    unlike the term-level check. The rationale for this decision is that
    unlike term-level pattern names, type names are often chosen expressly for
    documentation purposes, so using underscores in type names can make the
    documentation harder to read.

.. _unused-foralls:

.. index::
   single: unused foralls
   single: foralls, unused

A type variable bound by an explicit, user-written ``forall`` that the
rest of the type does not mention is an error in this compiler, not a
warning, and there is no flag for it: ``-Wunused-foralls`` and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist, and ``-W``
no longer lists it. The binder of a type signature, a nested ``forall``,
the existential ``forall`` of a data constructor, a rewrite rule's type
binders and a kind signature are all checked; the type variables of a
data, class or family declaration head are not, since dropping one of
those changes the kind. For instance: ::

    g :: forall a b c. (b -> b)

stops the module, reporting ``a`` and ``c``, under ``-w`` too. A type
variable has no underscore form: a wildcard binder is rejected in a
``forall`` telescope, so the fix is to delete the binder, or to use it. A
binder that is used only by a visible type application at the call sites
(``f :: forall a. Int`` with ``f @Bool``) counts as unused: the
application goes with the binder.

.. ghc-flag:: -Wunused-record-wildcards
    :shortdesc: Warn about record wildcard matches when none of the bound variables
      are used.
    :type: dynamic
    :reverse: -Wno-unused-record-wildcards
    :category:

    :since: 8.10

    .. index::
       single: unused, warning, record wildcards

    Report all record wildcards where none of the variables bound implicitly
    are used. For instance: ::


        data P = P { x :: Int, y :: Int }

        f1 :: P -> Int
        f1 P{..} = 1 + 3

    would report that the ``P{..}`` match is unused.

.. ghc-flag:: -Wredundant-bang-patterns
    :shortdesc: Warn about redundant bang patterns.
    :type: dynamic
    :reverse: -Wno-redundant-bang-patterns
    :category:

    :since: 9.2

    .. index::
       single: redundant, warning, bang patterns

    Report dead bang patterns, where dead bangs are bang patterns that under no
    circumstances can force a thunk that wasn't already forced. Dead bangs are a
    form of redundant bangs. The new check is performed in pattern-match coverage
    checker along with other checks (namely, redundant and inaccessible RHSs).
    Given ::


        f :: Bool -> Int
        f True = 1
        f !x   = 2

    The bang pattern on ``!x`` is dead. By the time the ``x`` in the second equation
    is reached, ``x`` will already have been forced due to the first equation
    (``f True = 1``). Moreover, there is no way to reach the second equation without
    going through the first one.

    Note that ``-Wredundant-bang-patterns`` will not warn about dead bangs that appear
    on a redundant clause. That is because in that case, it is recommended to delete
    the clause wholly, including its leading pattern match.

    Dead bang patterns are redundant. But there are bang patterns which are
    redundant that aren't dead, for example: ::


        f !() = 0

    the bang still forces the argument, before we attempt to match on ``()``. But it is
    redundant with the forcing done by the ``()`` match. Currently such redundant bangs
    are not considered dead, and ``-Wredundant-bang-patterns`` will not warn about them.

.. ghc-flag:: -Wredundant-record-wildcards
    :shortdesc: Warn about record wildcard matches when the wildcard binds no patterns.
    :type: dynamic
    :reverse: -Wno-redundant-record-wildcards
    :category:

    :since: 8.10

    .. index::
       single: unused, warning, record wildcards

    Report all record wildcards where the wild card match binds no patterns.
    For instance: ::


        data P = P { x :: Int, y :: Int }

        f1 :: P -> Int
        f1 P{x,y,..} = x + y

    would report that the ``P{x, y, ..}`` match has a redundant use of ``..``.

.. ghc-flag:: -Wredundant-strictness-flags
    :shortdesc: Warn about redundant strictness flags.
    :type: dynamic
    :reverse: -Wno-redundant-strictness-flags
    :category:

    :since: 9.4

    Report strictness flags applied to unlifted types. An unlifted type is
    always strict, and applying a strictness flag has no effect.

    For example: ::

        data T = T !Int#

.. ghc-flag:: -Wwrong-do-bind
    :shortdesc: warn about do bindings that appear to throw away monadic values
        that you should have bound instead
    :type: dynamic
    :reverse: -Wno-wrong-do-bind
    :category:

    :since: 6.12

    .. index::
       single: apparently erroneous do binding, warning
       single: do binding, apparently erroneous

    Report expressions occurring in ``do`` blocks that
    appear to lack a binding. For instance
    ``do { return (popInt 10) ; return 10 }`` would report the first
    statement in the ``do`` block as suspicious, as it has the type
    ``StackM (StackM Int)`` (which consists of two nested applications
    of the same monad constructor), but which is not then "unpacked" by
    binding the result. The warning is suppressed by explicitly
    mentioning in the source code that your program is throwing
    something away: ::

        do { _ <- return (popInt 10) ; return 10 }

    For almost all sensible programs this will indicate a bug, and you
    probably intended to write: ::

        do { popInt 10 ; return 10 }

.. ghc-flag:: -Winline-rule-shadowing
    :shortdesc: Warn if a rewrite RULE might fail to fire because the
        function might be inlined before the rule has a chance to fire.
        See :ref:`rules-inline`.
    :type: dynamic
    :reverse: -Wno-inline-rule-shadowing
    :category:

    :since: 7.8

    Warn if a rewrite RULE might fail to fire because the function might
    be inlined before the rule has a chance to fire. See
    :ref:`rules-inline`.

.. ghc-flag:: -Wcpp-undef
    :shortdesc: warn on uses of the `#if` directive on undefined identifiers
    :type: dynamic
    :category:

    :since: 8.2

    This flag passes ``-Wundef`` to the C pre-processor (if its being used)
    which causes the pre-processor to warn on uses of the `#if` directive on
    undefined identifiers.

.. ghc-flag:: -Wunbanged-strict-patterns
    :shortdesc: warn on pattern bind of unlifted variable that is neither bare
        nor banged
    :type: dynamic
    :reverse: -Wno-unbanged-strict-patterns
    :category:

    :since: 8.2

    This flag warns whenever you write a pattern that binds a variable whose
    type is unlifted, and yet the pattern is not a bang pattern nor a bare variable.
    See :ref:`glasgow-unboxed` for information about unlifted types.

.. ghc-flag:: -Wmissing-home-modules
    :shortdesc: warn when encountering a home module imported, but not listed
        on the command line. Useful for cabal to ensure GHC won't pick
        up modules, not listed neither in ``exposed-modules``, nor in
        ``other-modules``.
    :type: dynamic
    :reverse: -Wno-missing-home-modules
    :category:

    :since: 8.2

    When a module provided by the package currently being compiled
    (i.e. the "home" package) is imported, but not explicitly listed in
    command line as a target. Useful for Cabal to ensure GHC won't
    pick up modules, not listed neither in ``exposed-modules``, nor in
    ``other-modules``.

.. ghc-flag:: -Wpartial-fields
    :shortdesc: warn when defining a partial record field.
    :type: dynamic
    :reverse: -Wno-partial-fields
    :category:

    :since: 8.4

    The option :ghc-flag:`-Wpartial-fields` warns about a record field
    ``f`` that is defined in some, but not all, of the constructors of a
    data type, as record selection and update will be partial. For example, when
    :ghc-flag:`-Wpartial-fields` is enabled the compiler will emit a warning at
    the definition of ``Foo`` below: ::

        data Foo = Foo { f :: Int } | Bar

    The warning is suppressed if the field name begins with an underscore. ::

        data Foo = Foo { _f :: Int } | Bar

    A use of such a field's selector that may fail is an error at the
    use site (see :ref:`incomplete record selectors
    <incomplete-record-selectors>`), as is an update through the field
    that may fail (see :ref:`incomplete record updates
    <incomplete-record-updates>`); this warning reports the definition
    site.

.. ghc-flag:: -Wunused-packages
    :shortdesc: warn when package is requested on command line, but not needed.
    :type: dynamic
    :reverse: -Wno-unused-packages
    :category:

    :since: 8.10

    The option :ghc-flag:`-Wunused-packages` reports packages, specified on
    the command line via :ghc-flag:`-package ⟨pkg⟩` or
    :ghc-flag:`-package-id ⟨unit-id⟩`, that no module of the compilation
    imports a module of (a package loaded as a plugin with
    :ghc-flag:`-fplugin=⟨module⟩` counts as imported). In this compiler it
    is on by default and an error: a ``cabal`` component whose
    ``build-depends`` names a package none of its modules import fails to
    build, as does a package whose Hadrian dependency step (``ghc -M``)
    names one. ``-Wwarn=unused-packages`` (or a bare ``-Wwarn``) makes it a
    warning, ``-Wno-unused-packages`` turns it off. The check runs in
    ``--make`` and ``-M`` mode only, so a module compiled on its own is
    never checked, and a package a package environment file exposes is
    never reported, since such a file lists a whole project's packages.

    This warning interacts poorly with GHCi because most invocations will pass
    a large number of ``-package`` arguments on the initial load. Therefore if
    you modify the targets using ``:load`` or ``:cd`` then the warning will be
    silently disabled if it's enabled (see :ghc-ticket:`21110`).


.. ghc-flag:: -Winvalid-haddock
    :shortdesc: warn when a Haddock comment occurs in an invalid position
    :type: dynamic
    :reverse: -Wno-invalid-haddock
    :category:

    :since: 9.0

    When the ``-haddock`` option is enabled, GHC collects documentation
    comments and associates them with declarations, function arguments, data
    constructors, and other syntactic elements. Documentation comments in
    invalid positions are discarded::

        myValue =
          -- | Invalid (discarded) comment in an expression
          2 + 2

    This warning informs you about discarded documentation comments.
    It has no effect when :ghc-flag:`-haddock` is disabled.

.. _operator-whitespace-ext-conflict:

.. index::
   single: operator whitespace; extension conflict

A prefix or tight infix occurrence of an operator that some extension reads
as syntax is an error in this compiler, not a warning, and there is no flag
for it: ``-Woperator-whitespace-ext-conflict`` and its ``-Wno-``,
``-Werror=`` and ``-Wwarn=`` forms no longer exist. The spellings are:

* ``$x`` and ``$$x``, an untyped or typed splice under
  :extension:`TemplateHaskell`;
* ``%m``, a multiplicity annotation under :extension:`LinearTypes`;
* ``f.g`` and ``(.f)``, record field selection under
  :extension:`OverloadedRecordDot`.

Each is accepted with the extension that gives it its meaning and rejected
without it; written with whitespace (``f $ x``, ``f . g``, ``(. f)``) the
operator is read the same way under every extension. The occurrence types
are those of :ghc-flag:`-Woperator-whitespace`, which covers every other
operator.

.. ghc-flag:: -Woperator-whitespace
    :shortdesc: warn on prefix, suffix, and tight infix uses of infix operators
    :type: dynamic
    :reverse: -Wno-operator-whitespace
    :category:

    :since: 9.2

    There are four types of infix operator occurrences, as defined by
    `GHC Proposal #229 <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0229-whitespace-bang-patterns.rst>`__::

      a ! b   -- a loose infix occurrence
      a!b     -- a tight infix occurrence
      a !b    -- a prefix occurrence
      a! b    -- a suffix occurrence

    A loose infix occurrence of any operator is always parsed as an infix
    operator, but other occurrence types may be assigned a special meaning.
    For example, a prefix ``!`` denotes a bang pattern, and a prefix ``$``
    denotes a :extension:`TemplateHaskell` splice.

    This warning encourages the use of loose infix occurrences of all infix
    operators, to prevent possible conflicts with future language extensions.

.. ghc-flag:: -Wauto-orphans
    :shortdesc: *(deprecated)* Does nothing
    :type: dynamic

    :since: 7.4

    Does nothing.

.. ghc-flag:: -Wmissing-space-after-bang
    :shortdesc: *(deprecated)* Does nothing
    :type: dynamic

    :since: 8.8

    Does nothing.

.. ghc-flag:: -Wderiving-typeable
    :shortdesc: warn when Typeable is derived
    :type: dynamic
    :reverse: -Wno-deriving-typeable
    :category:

    :since: 7.10

    This flag warns when ``Typeable`` is listed in a deriving clause
    or derived with :extension:`StandaloneDeriving`.

    Since GHC 7.10, ``Typeable`` is automatically derived for all types.
    Thus, deriving ``Typeable`` yourself is redundant.

.. ghc-flag:: -Wambiguous-fields
    :shortdesc: warn about ambiguous field selectors or updates
    :type: dynamic
    :category:

    :since: 9.2

    The option :ghc-flag:`-Wambiguous-fields` warns about occurrences of
    fields in selectors or updates that depend on the deprecated mechanism for
    type-directed disambiguation.  This mechanism will be removed in a future
    GHC release, at which point these occurrences will be rejected as ambiguous.
    See the proposal `DuplicateRecordFields without ambiguous field access
    <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0366-no-ambiguous-field-access.rst>`_
    and :ref:`duplicate-record-fields` for further details.

.. ghc-flag:: -Wforall-identifier
    :shortdesc: *(deprecated)* Does nothing
    :type: dynamic

    :since: 9.4

    This warning is deprecated. It no longer has any effect since GHC 9.10.

    In the past, GHC used to accept ``forall`` as a term-level identifier:
    ::

        -- from constraints-0.13
        forall :: forall p. (forall a. Dict (p a)) -> Dict (Forall p)
        forall d = ...

    In accordance with `GHC Proposal #281 <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0281-visible-forall.rst>`__,
    this is no longer possible, as ``forall`` has become a proper keyword.
    :ghc-flag:`-Wforall-identifier` was used in the migration period before the
    breaking change took place.

.. ghc-flag:: -Wunicode-bidirectional-format-characters
    :shortdesc: warn about the usage of unicode bidirectional layout override characters
    :type: dynamic
    :category:

    :since: 9.0.2

    Explicit unicode bidirectional formatting characters can cause source code
    to be rendered misleadingly in many viewers. We warn if any such character
    is present in the source.

    Specifically, the characters disallowed by this warning
    are those which are a part of the 'Explicit Formatting`
    category of the `Unicode Bidirectional Character Type Listing
    <https://www.unicode.org/reports/tr9/#Bidirectional_Character_Types>`_

.. ghc-flag:: -Wgadt-mono-local-binds
    :shortdesc: warn when pattern matching on a GADT without MonoLocalBinds
    :type: dynamic
    :reverse: -Wno-gadt-mono-local-binds

    :since: 9.4.1

    This warning is triggered on pattern matching involving GADTs,
    if :extension:`MonoLocalBinds` is disabled.
    Type inference can be fragile in this case.

    See the `OutsideIn(X) <https://www.microsoft.com/en-us/research/publication/outsideinx-modular-type-inference-with-local-assumptions/>`__
    paper (section 4.2) and :ref:`mono-local-binds` for more details.

    To resolve this warning, you can enable :extension:`MonoLocalBinds`
    or an extension implying it (:extension:`GADTs` or
    :extension:`TypeFamilies`).

    The warning is also triggered when matching on GADT-like
    pattern synonyms (i.e. pattern synonyms containing equalities in provided
    constraints).

    In previous versions of GHC (9.2 and below), it was an error
    to pattern match on a GADT if neither :extension:`GADTs`
    nor :extension:`TypeFamilies` were enabled.

.. ghc-flag:: -Wtype-equality-out-of-scope
    :shortdesc: warn when type equality ``a ~ b`` is used despite being out of scope
    :type: dynamic
    :reverse: -Wno-type-equality-out-of-scope

    :since: 9.4.1
    :default: on

    In accordance with `GHC Proposal #371
    <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0371-non-magical-eq.md>`__,
    the type equality syntax ``a ~ b`` is no longer built-in. Instead, ``~`` is
    a regular type operator that can be imported from ``Data.Type.Equality`` or
    ``Prelude``.

    To minimize breakage, a compatibility fallback is provided: whenever ``~``
    is used but is not in scope, the compiler assumes that it stands for a type
    equality constraint. The warning is triggered by any code that relies on
    this fallback. It can be addressed by bringing ``~`` into scope explicitly.

    The likely culprit is that you use a custom Prelude. In this case,
    consider updating your custom Prelude to re-export ``~`` from
    ``Data.Type.Equality``.

.. ghc-flag:: -Wtype-equality-requires-operators
    :shortdesc: warn when type equality ``a ~ b`` is used despite being out of scope
    :type: dynamic
    :reverse: -Wno-type-equality-requires-operators

    :since: 9.4.1

    In accordance with `GHC Proposal #371
    <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0371-non-magical-eq.md>`__,
    the type equality syntax ``a ~ b`` is no longer built-in. Instead, ``~`` is
    a regular type operator that requires the :extension:`TypeOperators` extension.

    To minimize breakage, ``~`` specifically (unlike other type operators) can
    be used even when :extension:`TypeOperators` is disabled. The warning is
    triggered whenever this happens, and can be addressed by enabling the
    extension.

.. ghc-flag:: -Wloopy-superclass-solve
    :shortdesc: *(deprecated)* warn when creating potentially-loopy superclass constraint evidence
    :type: dynamic
    :reverse: -Wno-loopy-superclass-solve

    :since: 9.6.1

    This warning is deprecated. It no longer has any effect since GHC 9.10.
    In the past, :extension:`UndecidableInstances` allowed potentially
    non-terminating evidence for certain superclass constraints.
    This is no longer allowed, as explained in :ref:`undecidable-instances`.
    This warning was used during the transition period.

.. ghc-flag:: -Wterm-variable-capture
    :shortdesc: warn when an implicitly quantified type variable captures a term's name
    :type: dynamic

    :since: 9.8.1

    Under :extension:`RequiredTypeArguments`, implicit quantification of type variables does not take place
    if there is a term variable of the same name in scope.

    For example: ::

       a = 15
       f :: a -> a    -- NoRequiredTypeArguments: The ‘a’ is implicitly quantified
                      -- RequiredTypeArguments:   The ‘a’ refers to the term-level binding

    When :ghc-flag:`-Wterm-variable-capture` is enabled, GHC warns against implicit quantification
    that would stop working under :extension:`RequiredTypeArguments`.

.. ghc-flag:: -Wmissing-role-annotations
    :shortdesc: warn when type declarations don't have role annotations
    :type: dynamic
    :reverse: -Wno-role-annotations-signatures
    :category:

    :since: 9.8.1
    :default: off

    .. index::
         single: roles, missing

    If you would like GHC to check that every data type definition
    has a :ref:`role annotation <role-annotations>`, use the
    :ghc-flag:`-Wmissing-role-annotations` option.
    You can specify the role via :extension:`RoleAnnotations`.

    GHC will not warn about type class definitions with missing role annotations,
    as their default roles are the strictest: all nominal.
    In other words the type-class role cannot be accidentally left
    representational or phantom, which could affected the code correctness.

.. ghc-flag:: -Wimplicit-field-strictness
    :shortdesc: warn when constructor fields lack explicit strictness annotations
    :type: dynamic
    :reverse: -Wno-implicit-field-strictness
    :category:

    :since: 10.2.1
    :default: off

    .. index::
         single: strictness annotations, missing

    This warning reports data constructor fields that lack an explicit
    strictness annotation (``!`` or ``~``).

.. ghc-flag:: -Wimplicit-rhs-quantification
    :shortdesc: warn when type variables on the RHS of a type synonym are implicitly quantified
    :type: dynamic
    :reverse: -Wno-implicit-rhs-quantification
    :category:

    :since: 9.8.1
    :default: on (since 9.14.1)

    In accordance with `GHC Proposal #425
    <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0425-decl-invis-binders.rst>`__,
    GHC will stop implicitly quantifying over type variables that occur free on the
    right-hand side of a type synonym but are not mentioned on the left-hand side.
    Type synonym declarations that rely on this form of quantification should be rewritten with invisible binders.

    For example: ::

      type T1 :: forall a . Maybe a
      type T1    = 'Nothing :: Maybe a      -- old
      type T1 @a = 'Nothing :: Maybe a      -- new

    This warning detects code that will be affected by this breaking change.

.. ghc-flag:: -Wincomplete-export-warnings
    :shortdesc: warn when some but not all of exports for a name are warned about
    :type: dynamic
    :reverse: -Wno-incomplete-export-warnings

    :since: 9.8.1

    In accordance with `GHC Proposal #134
    <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0134-deprecating-exports-proposal.rst>`__,
    it is now possible to deprecate certain exports of a name without deprecating the name itself.

    As explained in :ref:`warning-deprecated-pragma`, when a name is exported in several ways in the same module,
    but only some of those ways have a warning, it will not end up deprecated when imported in another module.

    For example: ::

        module A (x) where

        x :: Int
        x = 2

        module M (
            {-# WARNING x "deprecated" #-} x
            module A
          )
        import A

    When :ghc-flag:`-Wincomplete-export-warnings` is enabled, GHC warns about exports
    that are not deprecating a name that is deprecated with another export in that module.

.. ghc-flag:: -Wbadly-levelled-types
    :shortdesc: warn when type binding is used at the wrong Template Haskell level.
    :type: dynamic
    :reverse: -Wno-badly-levelled-types

    :since: 9.14.1

    Consider an example: ::

        tardy :: forall a. Proxy a -> IO Type
        tardy _ = [t| a |]

    The type binding ``a`` is bound at level 0 but used at level 1.

    This is a badly levelled program, and the ``tardy (Proxy @Int)`` won't produce
    a type representation of ``Int``, but rather a local name ``a``.

.. ghc-flag:: -Wbadly-staged-types
    :shortdesc: A deprecated alias for :ghc-flag:`-Wbadly-levelled-types`
    :type: dynamic
    :reverse: -Wno-badly-staged-types

    :since: 9.10.1

    A deprecated alias for :ghc-flag:`-Wbadly-levelled-types`


.. ghc-flag:: -Winconsistent-flags
    :shortdesc: warn when command line options are inconsistent in some way.
    :type: dynamic
    :reverse: -Wno-inconsistent-flags

    :since: 9.8.1
    :default: on

    Warn when command line options are inconsistent in some way.

    For example, when using GHCi, optimisation flags are ignored and a warning is
    issued. Another example is :ghc-flag:`-dynamic` is ignored when :ghc-flag:`-dynamic-too`
    is passed.

.. ghc-flag:: -Wdefaulted-exception-context
    :shortdesc: warn when an :base-ref:`Control.Exception.Context.ExceptionContext`
                implicit parameter is defaulted to
                :base-ref:`Control.Exception.Context.emptyExceptionContext`.
    :type: dynamic
    :reverse: -Wno-defaulted-exception-context

    :since: 9.10.1

    Introduced in GHC 9.10.1 with the introduction of an implicit
    :base-ref:`Control.Exception.Context.ExceptionContext` context to
    :base-ref:`Control.Exception.SomeException`. To preserve compatibility
    with earlier compilers, this constraints is implicitly defaulted to
    :base-ref:`Control.Exception.Context.emptyExceptionContext` when no other
    evidence is available. As this behavior may result in dropped exception context
    this warning is provided to give notice when defaulting occurs.

.. ghc-flag:: -Wdefaulted-callstack
    :shortdesc: warn when an implicit :base-ref:`GHC.Stack.CallStack` parameter
                is defaulted to the empty stack.
    :type: dynamic
    :reverse: -Wno-defaulted-callstack

    :since: 10.2.1

    When a function with a :base-ref:`GHC.Stack.HasCallStack` constraint is
    called from a definition that does *not* provide one, the implicit
    :base-ref:`GHC.Stack.CallStack` parameter is defaulted to the empty stack,
    so at such call sites the call stack is cut off and does not include the
    enclosing definition's callers.

    This might be desirable; e.g. perhaps the user selectively added some
    :base-ref:`GHC.Stack.HasCallStack` constraints to help isolate the caller of
    a failing call to ``head``. But it can also be a source of surprise if the
    user wants complete call stacks. Hence, ``-Wdefaulted-callstack`` (off by
    default) reports every such defaulting point (including a bare use of an
    implicit parameter of type :base-ref:`GHC.Stack.CallStack` that defaults).

    In cases when a :base-ref:`GHC.Stack.HasCallStack` constraint cannot be
    supplied using a type signature (e.g. the body of ``main`` or a method in an
    instance of a class whose type signature lacks a
    :base-ref:`GHC.Stack.HasCallStack` constraint), the user can silence the
    warning by bringing an empty stack into scope explicitly with
    :base-ref:`GHC.Stack.withEmptyCallStack`:

    .. code-block:: haskell

        main :: IO ()
        main = withEmptyCallStack $ do
          ...
          error "oops" -- no warning here
          ...

.. ghc-flag:: -Wview-pattern-signatures
    :shortdesc: warn when a view pattern is used with type signature without
                explicit parens
    :type: dynamic
    :reverse: -Wno-view-pattern-signatures

    :since: 9.12.1

    Introduced in GHC 9.12.1 in accordance with `GHC Proposal #281 <https://github.com/ghc-proposals/ghc-proposals/blob/master/proposals/0281-visible-forall.rst>`__,
    this flag controls the warning about unparenthesized occurrences of pattern
    signatures on the RHS of view patterns. Example: ::

      f (g -> p :: t) = ()

    The way it is parsed will change in a future GHC release: ::

      f (g -> (p :: t)) = ()  -- current (legacy) parse
      f ((g -> p) :: t) = ()  -- future parse

    Unless ``g`` is an endofuction (i.e. its input and output have the same
    type), this will break the program.

    To make the code forwards-compatible and silence the warning, users are
    advised to add parentheses manually.

.. ghc-flag:: -Wunusable-unpack-pragmas
    :shortdesc: warn when an ``{-# UNPACK #-}`` pragma is unusable
    :type: dynamic
    :reverse: -Wno-unusable-unpack-pragmas

    :since: 9.14.1
    :default: on

    Warn on unusable ``{-# UNPACK #-}`` pragmas in data type declarations.
    Examples::

        data T = MkT {-# UNPACK #-} !(Int -> Bool)

        data G where
          MkG :: {-# UNPACK #-} !G -> G

        type family F a where {}
        data R a = MkR { fld :: {-# UNPACK #-} !(F a) }

    A possible reason for this warning is that the ``{-# UNPACK #-}`` pragma was
    applied to one of the following:

      * a function type ``a -> b``
      * a recursive use of the data type being defined
      * a sum type that cannot be unpacked
      * a type/data family application with no matching instance in the environment

    However, it is deliberately **not** emitted if:

      * the failure occurs in an indefinite package in Backpack
      * the pragma is usable, but unpacking is disabled by :ghc-flag:`-O0`

.. ghc-flag:: -Wpattern-namespace-specifier
    :shortdesc: warn on uses of the ``pattern`` namespace specifier
    :type: dynamic
    :reverse: -Wno-pattern-namespace-specifier

    :since: 9.14.1
    :default: off

    Warn when the deprecated ``pattern`` namespace specifier is used in
    import/export lists, e.g. ::

        import Data.List.NonEmpty (pattern (:|))

    To silence the warning, use the ``data`` keyword instead:
    ::

        import Data.List.NonEmpty (data (:|))

.. ghc-flag:: -Wunrecognised-modifiers
    :shortdesc: warn when an unrecognised modifier is used
    :type: dynamic
    :reverse: -Wno-unrecognised-modifiers

    :since: 10.0

    :default: on

    Emits a warning when a modifier is used with a kind that isn't expected in
    this context. Examples: ::

      f :: a %True -> a
      g :: a %(k :: Int) -> a

.. ghc-flag:: -Wsemaphore-open-failure
    :shortdesc: warn when GHC cannot open the ``-jsem`` semaphore.
    :type: dynamic
    :reverse: -Wno-semaphore-open-failure
    :category:

    :since: 10.0.1

    Warn when GHC is invoked with :ghc-flag:`-jsem` but the semaphore
    cannot be opened (e.g. the socket does not exist, the protocol
    version is incompatible, or a system error occurred).  When this
    occurs, GHC ignores ``-jsem`` and compiles modules sequentially.

    A common cause is ``cabal-install`` and GHC being built against
    different versions of the ``semaphore-compat`` library; upgrading
    both to versions that use the same protocol resolves the mismatch.

----

If you're feeling really paranoid, the :ghc-flag:`-dcore-lint` option is a good choice.
It turns on heavyweight intra-pass sanity-checking within GHC. (It checks GHC's
sanity, not yours.)
