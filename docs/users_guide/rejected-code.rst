.. _rejected-code:

Code that GHC rejects
---------------------

.. index::
   single: errors, always reported

Beside type errors and names out of scope, GHC rejects a module with any of
the code below. Each is an error that no flag turns off or makes a warning.

Imports and exports
===================

.. _unused-imports:

.. index::
   single: unused imports
   single: imports, unused

An import the module makes no use of is an error. A module that imports a
module and uses nothing from it, or lists a name in an import list and uses
nothing of it, does not compile; a ``{-# SOURCE #-}`` import that no import
cycle requires draws a warning. The form ``import M()`` is never reported,
because it is a useful idiom for importing instance declarations, which are
anonymous in Haskell, and neither is ``import Prelude hiding (...)``.
``-ddump-minimal-imports`` (see :ref:`hi-options`) writes the import lists a
module needs.

.. _dodgy-imports:

.. index::
   single: dodgy imports
   single: imports, dodgy

An import item that cannot mean what it says is an error. The two cases
are:

-  A datatype ``T`` imported with all constructors, i.e. ``T(..)``, when
   ``T`` has been exported abstractly, i.e. as ``T``, or is a type synonym,
   so that the item brings nothing but ``T`` itself into scope.

-  An ``import`` statement that hides an entity the module does not
   export (see :ref:`hiding-unexported`), or names a constructor, field or
   method that the hidden type or class does not have.

.. _dodgy-exports:

.. index::
   single: dodgy exports
   single: exports, dodgy

An export item that cannot mean what it says is an error. The three cases
are:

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

.. _duplicate-exports:

.. index::
   single: duplicate exports
   single: export lists, duplicates

An entity exported twice is an error. An export list does not compile when
it names an entity in two items explicitly (``f, f``; ``T(..), T(A)``;
``C(m), m``), or in one item alone and in another that covers it (``fmap,
Functor(..)``; ``module Data.Functor, fmap``), when it names the same
``module M`` twice, a namespace wildcard ``type ..`` or ``data ..`` twice,
or a named default declaration twice. The same entity exported by two
``module`` items, or by a ``module`` item and a ``T(..)`` item, or as a
class and as its associated type (``C(..), T(..)``), is accepted: see
``Note [Exporting duplicate declarations]`` in ``GHC.Tc.Gen.Export``.

.. _unused-packages:

.. index::
   single: unused packages
   single: packages, unused

A package named on the command line that the component does not use is an
error. When ``ghc --make`` or ``ghc -M`` compiles a component, which is how
``cabal`` builds one, each package of a ``-package`` or ``-package-id``
flag (a ``build-depends`` entry, for ``cabal``) must be used by a module of
the component: one of its modules is imported (an empty import ``import
M ()`` counts, which is the way to record a dependency that serves
otherwise, such as a package filling a Backpack signature), it provides a
plugin (``-fplugin``), or the component re-exports one of its modules
(``-reexported-module``). The error names the component (GHC-42258).

The rule needs every module of the component in the compilation, so it
holds only there: for the targets the command line gives, each unit of a
multi-unit session with at least one of them. GHCi, ``ghc -e``,
``runghc`` and programs that choose their own targets through the GHC API
are not checked, since what the modules not loaded import is unknown. A
package a package environment file exposes is never reported, since such a
file lists a whole project's packages, nor is a package without exposed
modules, which serves its C code or link flags.

Scope
=====

.. _name-shadowing:

.. index::
   single: shadowing
   single: names, shadowed

A binding that hides another binding of the same name is an error. A
let- or where-bound function or variable, a variable bound by a pattern (of
a function equation, a lambda, a case alternative, a ``do`` bind), a type
variable of an explicit ``forall`` and a variable of a rewrite rule may not
have the name of a variable already in scope: an enclosing local binding, a
top-level definition of the module, or a name imported unqualified. For
example: ::

    f = ... let f = id in ... f ...   -- the inner f hides the outer one
    g map = length map                -- map hides Prelude's map

both stop the module; the fix is another name for the inner binding (``f'``,
``xs``). A name beginning with an underscore is never reported, and neither
is a variable named like a record field, since a pun binds exactly such a
variable. A statement at the GHCi prompt may rebind an earlier binding or an
imported name, as a top-level definition may; the bindings inside it are
checked. The code of a derived instance is not checked.

Unused code
===========

.. _unused-top-binds:

.. index::
   single: unused binds, error
   single: binds, unused

A top-level definition that nothing uses is an error. A top-level
definition brings a name into scope: a function or variable, a type
constructor or class, a data constructor, a record field, a class method.
If the name is neither exported nor used, the module is rejected, except
when the name starts with an underscore, which is the way to keep such a
definition. A module without an export list exports everything, so it is
never affected; a module without a header is ``module Main (main)``. A name
is regarded as "used" if

-  It is exported, or

-  It appears in the right hand side of a binding that binds at least one
   used name, or in an instance declaration, a rule or an annotation.

A binding whose name starts with an underscore is used only when something
references it, like any other: its name is not reported, but what only its
right-hand side mentions is unused. The constructors of a type with a
deriving clause, and the record fields a derived ``Read``, ``Show`` or
``Generic`` instance needs, count as used. In an ``hs-boot`` file only a
definition without a parent is reported. For example: ::

    module A (f) where
    f = t rhs1     -- No error: f is exported
    t = rhs3       -- No error: f is used, and hence so is t
    g = h x        -- Error: g unused
    h = rhs2       -- Error: h is only used in the right-hand side
                   -- of another unused binding
    _w = True      -- No error: _w starts with an underscore
    _v = k         -- No error: _v starts with an underscore
    k = rhs4       -- Error: k is only used by _v, which is not used

.. _unused-local-binds:

.. index::
   single: unused local bindings
   single: binds, unused

A local binding that nothing uses is an error. A let- or where-bound
function or variable, or a variable of a local pattern binding, that
nothing uses stops the module. A name beginning with an underscore is never
reported, which is the way to keep such a binding, but it makes nothing in
its group used: in ``let !_y = g x; g z = z + 1 in x``, ``g`` is unused,
strict as ``_y`` is, and an effect wanted from ``g x`` is written in the
body (``g x `seq` x``). At the GHCi prompt a statement's binders count as
used.

.. _unused-pattern-binds:

.. index::
   single: unused binds, error
   single: binds, unused

A pattern binding that binds no variables at all is an error. The
exceptions are a lone wild-card pattern, a banged pattern, and any pattern
but a lazy one under :extension:`Strict`, which bangs it. For example: ::

    Just _ = rhs3    -- Error: unused pattern binding
    (_, _) = rhs4    -- Error: unused pattern binding
    _  = rhs3        -- No error: lone wild-card pattern
    !() = rhs4       -- No error: banged pattern; behaves like seq

In general a lazy pattern binding ``p = e`` is a no-op if ``p`` does not
bind any variables, whatever the type of ``p``. The motivation for allowing
lone wild-card patterns is they are not very different from ``_v = rhs3``,
which elicits no error; and they can be useful to add a type constraint,
e.g. ``_ = x::Int``. A banged pattern (see :ref:`bang-patterns`) is *not* a
no-op, because it forces evaluation, and is useful as an alternative to
``seq``.

.. _unused-matches:

.. index::
   single: unused matches
   single: matches, unused

A variable bound by a term-level pattern that nothing uses is an error. A
variable of a function equation, a lambda, a case alternative, a ``do`` bind
or a pattern signature that the right-hand side does not use stops the
module; ``f x y = []`` reports ``x`` and ``y``. A name beginning with an
underscore is never reported, which is the way to keep such a variable: ::

    f _x = True

Exempt are a bind statement at the GHCi prompt, a pattern quotation
(``[p| ... |]``, which has no right-hand side), the fields a record wildcard
``{..}`` brings into scope, and the code of a derived instance. Variables
that arise from type-level patterns, as found in type family and data
family instances, are described under :ref:`unused type patterns
<unused-type-patterns>`.

.. _unused-foralls:

.. index::
   single: unused foralls
   single: foralls, unused

A type variable bound by an explicit, user-written ``forall`` that the rest
of the type does not mention is an error. The binder of a type signature, a
nested ``forall``, the existential ``forall`` of a data constructor, a
rewrite rule's type binders and a kind signature are all checked; the type
variables of a data, class or family declaration head are not, since
dropping one of those changes the kind. For instance: ::

    g :: forall a b c. (b -> b)

stops the module, reporting ``a`` and ``c``. A type variable has no
underscore form: a wildcard binder is rejected in a ``forall`` telescope, so
the fix is to delete the binder, or to use it. A binder that is used only by
a visible type application at the call sites (``f :: forall a. Int`` with
``f @Bool``) counts as unused: the application goes with the binder.

.. _unused-type-patterns:

.. index::
   single: type patterns, unused

A type variable bound by the patterns of a type family or data family
instance and not used on the right-hand side is an error. ``type instance F
x y = []`` reports ``x`` and ``y``; a variable that occurs on the right-hand
side, that occurs twice in the patterns, or that belongs to the enclosing
class instance of an associated type is used; a name beginning with an
underscore is never reported, so ``type instance F _x _y = []`` or ``type
instance F _ _ = []`` is the form.

.. _unused-record-wildcards:

.. index::
   single: unused, record wildcards
   single: record wildcards, unused

A record wildcard pattern none of whose implicitly bound variables is used
is an error. The ``..`` of a pattern ``P{..}`` or ``P{x, ..}`` binds the
fields the pattern does not name; when the right-hand side uses none of them
the module stops. For instance: ::

    data P = P { x :: Int, y :: Int }

    f1 :: P -> Int
    f1 P{..} = 1 + 3

reports the ``P{..}`` match. The fix is to omit the ``..``, or to use a
variable it binds. A ``let`` or ``where`` binding ``P{..} = e`` is checked
the same way; the ``..`` of a record construction is not a pattern and is
never reported, and a construction ``P{..}`` in the right-hand side uses the
variables the pattern bound.

.. _redundant-record-wildcards:

.. index::
   single: redundant, record wildcards
   single: record wildcards, redundant

A record wildcard that binds no variable is an error. The ``..`` binds
nothing when the pattern names every field of the constructor, and when the
constructor has no fields, so a nullary record wildcard (``f T{..} = ()``
for ``data T = T``, GHC proposal 496) is rejected too. For instance: ::

    data P = P { x :: Int, y :: Int }

    f1 :: P -> Int
    f1 P{x,y,..} = x + y

reports the ``P{x, y, ..}`` match. The fix is to omit the ``..`` (``T{}``
for a constructor without fields).

.. _unused-do-bind:

.. index::
   single: unused do binding, error
   single: do binding, unused

A ``do`` statement that discards a value is an error. A statement of a
``do`` block other than the last that is not a binding and whose type is
not ``m ()`` silently throws information away; for instance in ``do { mapM
popInt xs ; return 10 }`` the first statement has the type ``StackM [Int]``
and not ``StackM ()``, and the ``[Int]`` value is not bound to anything, so
the module stops (GHC-81995). A statement at the GHCi prompt is checked the
same way. The fix is to say in the source that the program throws the value
away: ::

    do { _ <- mapM popInt xs ; return 10 }

Of course, in this particular situation you can do even better: ::

    do { mapM_ popInt xs ; return 10 }

A result of type ``()`` passes, and so does one whose type nothing
constrains (that of a deferred out-of-scope variable, for instance). A
statement that discards an action of the monad of its own block is the
related error described under :ref:`wrong do bindings <wrong-do-bind>`.

.. _wrong-do-bind:

.. index::
   single: apparently erroneous do binding, error
   single: do binding, apparently erroneous

A ``do`` statement that discards an action of the monad of its own block is
an error. For instance in ``do { return (popInt 10) ; return 10 }`` the
first statement has the type ``StackM (StackM Int)``, two nested
applications of the same monad constructor, and the inner action is not
"unpacked" by binding the result, so the module stops (GHC-08838). The
statement is reported with this error rather than as a discarded value
(:ref:`unused do bindings <unused-do-bind>`) because for almost all sensible
programs it indicates a bug: you probably intended to write ::

    do { popInt 10 ; return 10 }

The statement's type is normalised first, through type synonyms, type
families and newtypes, so a nested action of a monad that is a newtype,
``IO`` included, is reported as a discarded value (GHC-81995) instead; the
two errors stop the module alike.

A program that means to throw the inner action away says so: ::

    do { _ <- return (popInt 10) ; return 10 }

Pattern matching
================

.. _incomplete-patterns:

.. index::
   single: incomplete patterns, error
   single: patterns, incomplete

A pattern match that can fail at runtime is an error. The function ``g``
below would fail when applied to a non-empty list, so the module does not
compile: ::

    g [] = 2

The error covers every construct that matches a pattern: the equations of a
function, a ``case`` expression, ``\case`` and ``\cases`` and a multi-way
if, the guards of a pattern binding, and the constructs with a single
pattern, a lambda, a pattern binding and a lazy pattern. A record update
that can fail is an error too (see :ref:`incomplete record updates
<incomplete-record-updates>`). A match that is complete only by an
invariant the compiler cannot see gets a final alternative that calls
``error``, or a ``COMPLETE`` pragma (see :ref:`complete-pragma`) when
opaque pattern synonyms cover the type (the checker sees through a
transparent synonym, which needs none); a pattern binding or a lambda whose
pattern can fail is written as a ``case`` with such an alternative: ::

    k = case f y of { Just k -> k; _ -> error "no k" }
    h = \case { [] -> 2; _ -> error "h: unexpected value" }

.. _decided-complete-pragmas:

.. index::
   single: COMPLETE pragma, unnecessary
   single: COMPLETE pragma, false

A ``COMPLETE`` pragma all of whose members are data constructors or
transparent pattern synonyms is an error: the checker decides its claim
without it. When the members cover their type the pragma is unnecessary;
when they do not, it is false, and the error names a value they miss,
which the pragma would otherwise let a match miss at runtime: ::

    data Choice a = Choice Bool a
    pattern L, R :: a -> Choice a
    pattern L a = Choice False a
    pattern R a = Choice True a
    {-# COMPLETE L, R #-}    -- unnecessary
    {-# COMPLETE L #-}       -- false: Choice True _ is not matched

A pragma whose members view through functions the checker cannot relate
(see :ref:`complete-pragma`) is believed when the checker cannot show
that they cover their type. One whose members cover their type is
unnecessary even when they view through a function: a match that needs
the pragma's information, an empty case at an index the view's result
rules out, scrutinises the view's result instead.

.. _overlapping-patterns:

.. index::
   single: overlapping patterns
   single: patterns, overlapping

A redundant pattern match is an error. A clause that earlier clauses make
unreachable, or a right-hand side the checker proves inaccessible, stops the
module, e.g., ::

    f :: String -> Int
    f []     = 0
    f (_:xs) = 1
    f "2"    = 2

where the last pattern match in ``f`` won't ever be reached, as the second
pattern overlaps it. The checker runs on every module, and a match that
needs more models than :ghc-flag:`-fmax-pmcheck-models=⟨n⟩` allows is an
error rather than checked imprecisely.

If the programmer is dead set on keeping a redundant clause, for example to
prevent bitrot, they can make use of a guard scrutinising
``GHC.Exts.considerAccessible`` to prevent the checker from flagging the
parent clause as redundant: ::

    g :: String -> Int
    g []                       = 0
    g (_:xs)                   = 1
    g "2" | considerAccessible = 2 -- No error!

Note that ``considerAccessible`` should come as the last statement of the
guard in order not to impact the results of the checker. E.g., if you
write ::

    h :: Bool -> Int
    h x = case (x, x) of
      (True,  True)  -> 1
      (False, False) -> 2
      (True,  False) | considerAccessible, False <- x -> 3

The pattern-match checker takes you by your word, will conclude that
``False <- x`` might fail and report that the pattern match is not
exhaustive. Put ``considerAccessible`` last to avoid such confusions.

Note that due to technical limitations, ``considerAccessible`` does not make
inaccessible code acceptable: that is an error (see :ref:`inaccessible code
<inaccessible-code>`).

.. _inaccessible-code:

.. index::
   single: inaccessible code
   single: inaccessible

Code that types make inaccessible is an error. A pattern match whose
constructor brings a contradiction into scope, which generally requires
GADTs or similar extensions, and an equation of a closed type family that
earlier equations overlap, stop the module. Derived instances are exempt,
since deriving ``Eq`` or ``Ord`` for a GADT produces such branches by
construction; ``-fdefer-type-errors`` does not defer the error, and
``considerAccessible`` does not silence it.

Take, for example, the following program ::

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

.. _incomplete-record-selectors:

.. index::
    single: incomplete record selectors
    single: record selectors, incomplete

A record selector applied where it may fail is an error. The selector of a
field that not every constructor of its type has fails at run time on the
other constructors; an application of it that the pattern-match checker
cannot prove safe stops the module, as does a ``HasField`` constraint
(``getField @"x"``, ``r.x``) solved for such a field, and a selector passed
as a function rather than applied. For example ::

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

as is a use at a type whose constructors all have the field (a GADT whose
other constructors have a different result type). The fix is such a match,
or a ``case`` on the constructors that have the field with an alternative
that calls ``error``.

.. _incomplete-record-updates:

.. index::
   single: incomplete record updates, error
   single: record updates, incomplete

A record update that can fail at runtime is an error. The function ``f``
below would fail when applied to ``Bar``, so the module does not
compile: ::

    data Foo = Foo { x :: Int }
             | Bar

    f :: Foo -> Foo
    f foo = foo { x = 6 }

An update after a match that rules the other constructors out is accepted,
as is one through pattern synonyms that cover the type, transparent ones
or ones a ``COMPLETE`` pragma (see :ref:`complete-pragma`) names: ::

    f :: Foo -> Foo
    f foo@Foo{} = foo { x = 6 }
    f Bar       = Bar

    g :: Foo -> Foo
    g foo = case foo of
      Bar -> error "g: Bar has no x"
      _   -> foo { x = 6 }

Records and instances
=====================

.. _missing-fields:

.. index::
   single: missing fields
   single: fields, missing

A record construction that leaves a field uninitialised is an error. ``C {
f = e }`` must give every field of ``C``, ``C {..}`` under
:extension:`RecordWildCards` must have every field in scope, and ``C {}`` is
accepted only for a constructor with no fields. A field the program never
forces can be written out as ``error "..."``.

.. _missing-methods:

.. index::
   single: missing methods
   single: methods, missing

An instance declaration that leaves out a method of the class's minimal
complete definition, or an associated type that has no default, is an
error. The minimal complete definition is every method without a default,
or what the class's ``MINIMAL`` pragma names (see :ref:`minimal-pragma`). A
method the program never calls can be written out as ``error "..."``. Two
kinds of instance are exempt, since neither can be used without a type
error: one whose context has an ``Unsatisfiable`` constraint, whose methods
are that constraint's error, and one whose context has a ``TypeError``
constraint. An instance in an ``hs-boot`` file or a Backpack signature
defines no methods and is not checked. A ``MINIMAL`` pragma that does not
name a method without a default draws a warning on the class declaration
(GHC-13511), and a call to such a method raises ``NoMethodError`` at run
time.

.. _noncanonical-monoid-instances:

.. index::
   single: noncanonical Monoid instances
   single: Monoid, mappend

A ``Monoid`` instance whose ``mappend`` is anything but ``(<>)`` is an
error, and so is a ``Semigroup`` instance whose ``(<>)`` is defined through
``mappend``: ``(<>) = mappend``, ``x <> y = mappend x y`` or ``x <> y = x
`mappend` y``. ``mappend`` and ``(<>)`` are the same operation, which the
``Semigroup`` instance defines; a second definition could disagree with
it, and a ``(<>)`` defined through the only ``mappend`` allowed would call
itself. Leave ``mappend`` out of the ``Monoid`` instance, which gives it
the class default ``mappend = (<>)``, and define the operation as ``(<>)``.
For example: ::

    instance Semigroup S where
      S a <> S b = S (a + b)

    instance Monoid S where
      mempty = S 0
      mappend (S a) (S b) = S (a + b)   -- rejected: delete it

.. _noncanonical-monad-instances:

.. index::
   single: noncanonical Monad instances
   single: Monad, return

A ``Monad`` instance whose ``return`` is anything but ``pure``, or whose
``(>>)`` is anything but ``(*>)``, is an error, and so is an
``Applicative`` instance whose ``pure`` is defined through ``return``
(``pure = return``, ``pure x = return x``) or whose ``(*>)`` is defined
through ``(>>)`` (``(*>) = (>>)``, ``a *> b = a >> b``). Each pair is one
operation, which the ``Applicative`` instance defines. Move the body of
``return`` into ``pure`` and that of a ``(>>)`` into ``(*>)``, and leave
``return`` and ``(>>)`` out of the ``Monad`` instance, which gives them
the class defaults ``return = pure`` and ``(>>) = (*>)``. For example: ::

    instance Applicative P where
      pure x = P (\s -> (x, s))         -- was: pure = return
      (<*>) = ap

    instance Monad P where
      P m >>= k = P (\s -> let (a, s') = m s in runP (k a) s')
      -- return x = P (\s -> (x, s))    -- rejected: moved into pure

Declarations
============

.. _useless-typeable:

.. index::
   single: Typeable, deriving

A derived ``Typeable`` instance is an error. ``Typeable`` in a deriving
clause, or a standalone ``deriving instance Typeable T``, stops the module:
every type has a ``Typeable`` instance already, and the declaration would
do nothing. Delete it, and the ``Typeable`` import it alone used.

.. _redundant-strictness-flags:

.. index::
   single: strictness flag, on an unlifted type

A strictness flag on a field of unlifted type is an error. An unlifted type
is always strict, so ``!`` on such a field has no effect, and a lazy
annotation ``~`` on one cannot be honoured: ::

    data T = T !Int#        -- error: the bang has no effect
    data U = U ~(Array# a)  -- error: the field cannot be lazy

Drop the flag: ``data T = T Int#``.

.. _unusable-unpack-pragmas:

.. index::
   single: UNPACK pragma, unusable

An ``{-# UNPACK #-}`` pragma that GHC cannot honour is an error. ::

    data T = MkT {-# UNPACK #-} !(Int -> Bool)

    data G where
      MkG :: {-# UNPACK #-} !G -> G

    type family F a where {}
    data R a = MkR { fld :: {-# UNPACK #-} !(F a) }

The pragma was applied to a function type, to a recursive use of the type
being defined, to a sum type that cannot be unpacked, or to a type or data
family application with no matching instance in the environment; a group of
declarations whose pragma needs an instance declared later in the module is
retried once the instance is known. The error is not reported in an
indefinite Backpack package, where the abstract type may become unpackable,
and a pragma that is usable but not acted on because unpacking is disabled
by :ghc-flag:`-O0` is accepted.

Expressions
===========

.. _overflowed-literals:

.. index::
   single: literals, overflowed

A literal outside the range of its type is an error. An integral literal,
boxed, unboxed or extended, whose value does not fit the type it is used at
(``300 :: Word8``, ``-1 :: Word``, ``128#Int8``), in an expression or a
pattern, stops the module. A literal written with a leading minus is
checked as the negated value, so ``-128 :: Int8`` is accepted. Write the
wrapped value, or convert at run time with ``fromInteger`` or
``fromIntegral``.

.. index::
   single: negation, before a tighter operator

A negation before a tighter operator is an error. A prefix minus binds
tighter than any operator, where Haskell 2010 gives it the precedence of
subtraction, so an expression whose value the difference could change stops
the module: a negation, or a negative literal, that begins the left operand
of an operator with a precedence above 6 (``-x ^ 2``, ``-x `div` y``, the
section ``(-x ^)``). Write ``-(x ^ 2)`` or ``(-x) ^ 2``. ``*`` and ``/`` are
exempt, since the value is the same, but do not hide the minus from an
operator after them (``-x * y `mod` z``); see :ref:`lexical-negation`.

.. _empty-enumerations:

.. index::
   single: enumerations, empty

An empty enumeration is an error. An arithmetic sequence of integral or
character literals whose bounds make it empty (``[5 .. 3]``, ``[1, 3 ..
0]``, ``['b' .. 'a']``) stops the module; a sequence with a bound that is
not a literal is not checked.

.. _identities:

.. index::
   single: identity conversions, error

An identity conversion is an error. A call of ``fromIntegral``,
``realToFrac``, ``toInteger`` or ``toRational`` at a type ``T -> T``
converts nothing and stops the module; omit the call. The left-hand side of
a ``RULES`` pragma and the call of a ``SPECIALISE`` pragma are exempt, since
their purpose is to optimise such a conversion, and so is the code the
compiler generates for a derived instance (a newtype-derived ``Integral``
calls ``toInteger`` at its representation type).

Pragmas and rules
=================

.. _unrecognised-pragmas:

.. index::
   single: pragmas, unrecognised

An unrecognised pragma is an error. A ``{-# NAME ... #-}`` whose ⟨NAME⟩ GHC
does not know stops the module, with a suggestion when a known pragma's
name is close; the lexer skips the pragma as a comment after reporting it,
so the parse goes on. The one pragma of another tool accepted silently is
``HLINT``. The pragmas of other Haskell implementations (``OPTIONS_HUGS``,
``OPTIONS_NHC98``, ``OPTIONS_JHC``, ``OPTIONS_YHC``, ``OPTIONS_CATCH``,
``OPTIONS_DERIVE``, ``CFILES`` and ``CONTRACT``) are unrecognised like any
other name.

.. _misplaced-pragmas:

.. index::
   single: pragmas, misplaced

A misplaced file-header pragma is an error. A ``LANGUAGE``, ``OPTIONS_GHC``
or ``OPTIONS_HADDOCK`` pragma in the body of the module, after the
``module`` keyword or the first import, stops the module before it is
parsed, with the hint to move the pragma into the header; such a pragma has
no effect there.

.. _inline-rule-shadowing:

.. index::
   single: rules, shadowed by inlining

A rewrite RULE that may never fire is an error. The rule's head function, or
a function applied in one of the rule's argument patterns, might be inlined
before the rule has a chance to fire, when its inlining is active in the
phase in which the rule becomes active (see :ref:`rules-inline`); or another
rule for such a function, one the user wrote or a class method's built-in
selector rule, might fire first. The fix is an ``INLINE [n]`` or ``NOINLINE
[n]`` pragma on the function, a phase on the competing rule, or deleting
the rule; a rule whose argument pattern is a class method applied at a
known instance cannot be rescued, since the selector rule has no phase. The
built-in rules of primitive operations, which fold constant arguments, do
not count as competing: ``intToInt8# (int8ToInt# x) = x`` is accepted
although ``int8ToInt#`` has folding rules.

.. _rule-lhs-equalities:

.. index::
   single: rules, equality constraints on the left-hand side

A RULE whose left-hand side gives rise to equality constraints that GHC
cannot quantify over is an error. Quantified over such equalities (a type
family application in the rule's type, say), the rule could never fire. The
error names the constraints; fix the rule's type, for instance by
instantiating the function with a type application on the left-hand side
so that the family reduces, or delete the rule.

.. _useless-specialisations:

.. index::
   single: SPECIALISE pragma, useless

A SPECIALISE pragma that GHC cannot act on is an error. The two cases are a
pragma for a class method selector and one for a NOINLINE function, whose
specialisation would inherit the NOINLINE. A pragma that specialises no
class dictionary away, such as ``{-# SPECIALISE foo :: Int -> Int #-}`` for
``foo :: a -> a``, is accepted, since instantiating the type alone can let
the simplifier remove dead branches.

.. _specialise-multiple-signatures:

.. index::
   single: SPECIALISE pragma, several signatures

A SPECIALISE pragma with several comma-separated type signatures, such as
``{-# SPECIALISE foo :: Int -> Int, Double -> Double #-}``, is an error.
Write one pragma per signature: ::

    {-# SPECIALISE foo :: Int -> Int #-}
    {-# SPECIALISE foo :: Double -> Double #-}

The same holds for ``SPECIALISE INLINE`` and for a pragma that specialises
an expression (``{-# SPECIALISE foo 3 :: Int -> Int #-}``).

.. _trustworthy-safe:

.. index::
   single: Trustworthy, on a module inferred safe
   single: Safe Haskell; Trustworthy module inferred safe, error

A module marked :extension:`Trustworthy` that Safe Haskell infers to be safe
is an error. :extension:`Trustworthy` says that the author vouches for code
that GHC cannot show to be safe; for a module that GHC can, the right mark is
:extension:`Safe`, which GHC then checks. A module with rewrite rules, which
:extension:`Safe` would drop, is exempt. A module with
:extension:`DerivingVia`, :extension:`TemplateHaskell` or
:extension:`GeneralisedNewtypeDeriving`, which :extension:`GHC2021` and
:extension:`GHC2024` turn on, is never inferred safe, so it is never reported.

.. index::
   single: hs-boot file; with another Safe Haskell mark than its module, error
   single: Safe Haskell; mark of an hs-boot file, error

An ``hs-boot`` file marked :extension:`Safe`, :extension:`Trustworthy` or
:extension:`Unsafe` whose module has another mark, or none, is an error: a
module that imports the ``hs-boot`` file relies on its mark before GHC has
seen the module itself. Give both files the same mark. An ``hs-boot`` file
without a mark goes with any module, but GHC infers nothing for it, so a
:extension:`Safe` module cannot import it (see :ref:`safe-inference`).

Lexical syntax and comments
===========================

.. _tabs:

.. index::
   single: tabs, error

A tab character in the code of a source file is an error. The lexer reports
the first tab of a module and counts the others ("and in N further
locations"). A tab inside a comment, a string or a character literal is not
code and is accepted. Replacing a tab in layout with spaces up to the next
multiple of eight columns keeps the layout.

.. _bidirectional-format-characters:

.. index::
   single: Unicode; bidirectional formatting characters
   single: bidirectional formatting characters, error

A Unicode explicit bidirectional formatting character anywhere in a source
file is an error: in code, in a comment and in a string or character literal
alike. Such a character changes the order in which an editor, a terminal or
a code review tool displays the text around it, but not the order in which
GHC reads it, so a program can look different from what it does: code can
appear to sit outside a comment that in fact contains it, or a string can
appear to end before text that is in fact part of it. The characters are the
nine of the explicit formatting category of the `Unicode Bidirectional
Algorithm <https://www.unicode.org/reports/tr9/#Bidirectional_Character_Types>`_:

========== ======================================
Code point Name
========== ======================================
U+202A     LEFT-TO-RIGHT EMBEDDING (LRE)
U+202B     RIGHT-TO-LEFT EMBEDDING (RLE)
U+202C     POP DIRECTIONAL FORMATTING (PDF)
U+202D     LEFT-TO-RIGHT OVERRIDE (LRO)
U+202E     RIGHT-TO-LEFT OVERRIDE (RLO)
U+2066     LEFT-TO-RIGHT ISOLATE (LRI)
U+2067     RIGHT-TO-LEFT ISOLATE (RLI)
U+2068     FIRST STRONG ISOLATE (FSI)
U+2069     POP DIRECTIONAL ISOLATE (PDI)
========== ======================================

The error names the first such character and its offset in the file, and
lists the offsets of the others. A string or character literal that must
hold one writes it as an escape, ``"\x202E"`` or ``'\x2067'``. The check
reads the text the parser reads, after the C preprocessor and the literate
script filter, so a character in a branch that CPP drops or in the prose of
a literate file is not seen. Other right-to-left text, such as Arabic or
Hebrew letters in a string or a comment, is accepted.

.. _operator-whitespace-ext-conflict:

.. index::
   single: operator whitespace; extension conflict

A prefix or tight infix occurrence of an operator that some extension reads
as syntax is an error. The spellings are:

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

.. _invalid-haddock:

.. index::
   single: Haddock comments, invalid

Under :ghc-flag:`-haddock`, a misplaced documentation comment is an error.
With :ghc-flag:`-haddock`, GHC collects documentation comments (``-- |``,
``-- ^``, ``-- *``, ``-- $``, ``{-| -}``) and attaches them to declarations,
function arguments, data constructors and other syntactic elements. A
documentation comment in a position where it attaches to nothing stops the
module, and so does a second one for an entity that already has one::

    myValue =
      -- | Invalid comment in an expression
      2 + 2

Make such a comment an ordinary one (``--``), or move it to what it
documents. Without :ghc-flag:`-haddock` documentation comments are ordinary
comments and are never checked.
