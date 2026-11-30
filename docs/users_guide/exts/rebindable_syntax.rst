.. _rebindable-syntax:

Rebindable syntax and the implicit Prelude import
-------------------------------------------------

This compiler never imports the ``Prelude`` module implicitly: it has no
``ImplicitPrelude`` extension, and every module names what it uses from the
``Prelude`` in an import of its own, ``import Prelude (foo)`` bringing
``foo`` alone into scope. (GHCi still imports the ``Prelude`` into the
interactive context.) A module that wants a Prelude of its own imports that
one instead.

Nor does it have a ``RebindableSyntax`` extension: its syntax is always
rebindable. Suppose you are importing a Prelude of your own in order to
define your own numeric class hierarchy. It completely defeats that purpose
if the literal "1" means "``Prelude.fromInteger 1``", which is what the
Haskell Report specifies. So the following pieces of built-in syntax refer
to *whatever is in scope* under the standard name, not to the Prelude
versions in particular; a module that imports the Prelude's ``fromInteger``
gets the Report's meaning, and one that imports another gets that one:

-  An integer literal ``368`` means "``fromInteger (368::Integer)``",
   rather than "``Prelude.fromInteger (368::Integer)``".

-  Fractional literals are handled in just the same way, except that the
   translation is ``fromRational (3.68::Rational)``.

-  String literals are also handled the same way, except that the
   translation is ``fromString ("368"::String)``.

-  The equality test in an overloaded numeric pattern uses whatever
   ``(==)`` is in scope.

-  Negation (e.g. "``- (f x)``") means "``negate (f x)``", both in
   numeric patterns, and expressions.

-  Conditionals (e.g. "``if`` e1 ``then`` e2 ``else`` e3") mean
   "``ifThenElse`` e1 e2 e3" when an ``ifThenElse`` other than the
   standard one is in scope, and keep the built-in meaning otherwise. The
   ``Prelude`` (and ``Data.Bool``) exports the standard ``ifThenElse``,
   which GHC recognises: a module that imports the ``Prelude`` whole keeps
   the built-in conditional, which works at every runtime representation
   where a function cannot, and one that lists its imports need not name
   it. However ``case`` expressions are unaffected.

-  "Do" notation is translated using whatever functions ``(>>=)``,
   ``(>>)``, and ``fail``, are in scope (not the Prelude versions). List
   comprehensions and parallel array comprehensions are unaffected.

-  List notation, such as ``[x,y]`` or ``[m..n]`` is also rebindable
   if you use ``-XOverloadedLists``; see :ref:`overloaded-lists`.

-  An overloaded label "``#foo``" means "``fromLabel @"foo"``", rather than
   "``GHC.OverloadedLabels.fromLabel @"foo"``" (see :ref:`overloaded-labels`).

In all cases, the static semantics should be
that of the desugared form, even if that is a little unexpected. For
example, the static semantics of the literal ``368`` is exactly that of
``fromInteger (368::Integer)``; it's fine for ``fromInteger`` to have
any of the types: ::

    fromInteger :: Integer -> Integer
    fromInteger :: forall a. Foo a => Integer -> a
    fromInteger :: Num a => a -> Integer
    fromInteger :: Integer -> Bool -> Bool

Be warned: rebinding comes with fewer checks than usual. Use
``-dcore-lint`` to typecheck the desugared program. If Core Lint is happy
you should be all right.

Custom Prelude modules named ``Prelude``
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

If you call your custom Prelude module ``Prelude`` and place it in a file called
``Prelude.hs``, then a module that writes ``import Prelude`` imports your
custom Prelude instead of the default one.

Here is an example that compiles: ::

    $ cat Prelude.hs
    module Prelude where

    a = ()

    $ cat B.hs
    module B where

    import Prelude

    foo = a

    $ ghc Prelude.hs B.hs
    [1 of 2] Compiling Prelude          ( Prelude.hs, Prelude.o )
    [2 of 2] Compiling B                ( B.hs, B.o )

``B.hs`` imports the new ``Prelude``.

Here is an example that does not compile::

    $ cat Prelude.hs
    module Prelude where

    foo = True

    $ ghc Prelude.hs
    [1 of 1] Compiling Prelude          ( Prelude.hs, Prelude.o )

    Prelude.hs:3:7: error: Data constructor not in scope: True

The original ``Prelude`` module is shadowed by the custom Prelude in this case.
To include the original Prelude in your custom Prelude, you can explicitly
import it with the ``-XPackageImports`` option and ``import "base" Prelude``.

A module may import only part of its ``Prelude``::

    $ cat Prelude.hs
    module Prelude where

    a = ()

    b = ()

    $ cat B.hs
    module B where

    import Prelude (b)

    -- a is not in scope: the import list does not name it
    foo = a
    qux = b

    $ ghc Prelude.hs B.hs
    [1 of 2] Compiling Prelude          ( Prelude.hs, Prelude.o )
    [2 of 2] Compiling B                ( B.hs, B.o )
      B.hs:5:7: error: [GHC-88464]
          Variable not in scope: a
          Suggested fix:
            Add 'a' to the import list in the import of 'Prelude'
            (at B.hs:3:1-18).
        |
      5 | foo = a
        |


Things unaffected by rebindable syntax
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Rebindable syntax does not apply to any code generated from a
``deriving`` clause or declaration. To see why, consider the following code: ::

    {-# LANGUAGE OverloadedStrings #-}
    newtype Text = Text String

    fromString :: String -> Text
    fromString = Text

    data Foo = Foo deriving Show

This will generate code to the effect of: ::

    instance Show Foo where
      showsPrec _ Foo = showString "Foo"

But because :extension:`OverloadedStrings` is enabled and the syntax is
rebindable, the ``"Foo"`` string literal would now be of type ``Text``, not
``String``, which ``showString`` doesn't accept! This causes the generated
``Show`` instance to fail to typecheck. It's hard to imagine any scenario where
it would be desirable have rebindable syntax behavior within derived code, so
GHC uses the standard names when checking derived code. GHCi's own internal
expressions and untyped Template Haskell quotes (see :ref:`th-rs`) use the
standard names too.

.. _postfix-operators:

Postfix operators
-----------------

.. extension:: PostfixOperators
    :shortdesc: Allow the use of postfix operators.

    :since: 7.10.1
    :status: Included in :extension:`GHC2024`, :extension:`GHC2021`

    Allow the use of post-fix operators

The :extension:`PostfixOperators` extension enables a small extension to the syntax
of left operator sections, which allows you to define postfix operators.
The extension is this: for any expression ``e`` and operator ``(!)``, the left
section ::

      (e !)

is equivalent (from the point of view of both type checking and
execution) to the expression ::

      ((!) e)

The strict Haskell 98 interpretation is that the section is equivalent to ::

      (\y -> (!) e y)

That is, the operator must be a function of two arguments. GHC allows it
to take only one argument, and that in turn allows you to write the
function postfix.

The extension does not extend to the left-hand side of function
definitions; you must define such a function in prefix form.
