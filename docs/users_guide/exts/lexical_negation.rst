.. _lexical-negation:
.. _negative-literals:

Negation and subtraction
------------------------

Whether a minus sign stands for negation or for subtraction is decided during
lexical analysis, by the whitespace around it. A minus sign that is preceded
by whitespace or an opening bracket and followed by neither is *prefix* and
stands for negation; every other minus sign is an ordinary infix operator.
This was the extension ``LexicalNegation``, which no longer exists, since the
behaviour is always on, and neither does ``NegativeLiterals``, which it
subsumes.

* In ``f -x``, the ``-x`` is the negation of ``x``, for any syntactically
  atomic expression ``x`` (a variable, a literal or a parenthesised
  expression), so ``f -x`` means ``f (-x)``. ``f - x`` and ``f-x`` are
  subtractions.

* ``(- x)`` is the right operator section of subtraction, as ``(% x)`` is for
  any other operator ``(%)``, and ``(-x)`` is the negation of ``x``. The two
  often have different types, so to mistake one for the other is likely to be
  a type error.

* A minus sign with whitespace after it and nothing to its left, as in
  ``x = - 5``, is a parse error.

* The prefix ``-`` binds tighter than any infix operator: ``-a % b`` is
  ``(-a) % b`` whatever the fixity of ``%``.

Haskell 2010 differs in each of these: it reads ``f -x`` as ``f - x``,
``(- x)`` as the negation of ``x``, ``- 5`` as a negation, and gives the
prefix minus the precedence of subtraction, 6.

Tighter operators
~~~~~~~~~~~~~~~~~

The last difference would change the value of an expression silently:
``-x ^ 2`` is ``-(x ^ 2)`` in Haskell 2010 and would be ``(-x) ^ 2`` here. A
negation that begins the left operand of an operator with a precedence above
6 is therefore an error, unless the parentheses say which is meant: ::

    f x   = -x ^ 2           -- error; write -(x ^ 2) or (-x) ^ 2
    g x y = -x `div` y       -- error; the two readings round differently
    h x   = (-x ^)           -- error, in a section too

``*`` and ``/`` are exempt, since negating a factor negates the product:
``-x * y`` and ``-x / y`` are accepted and mean ``(-x) * y`` and
``(-x) / y``. They do not hide the minus from an operator after them:
``-x * y `mod` z`` is an error, while ``-x * y ^ 2``, in which ``^`` applies
to ``y`` alone, is not. The operators are recognised by name, and a pattern
is not checked.

Negative literals
~~~~~~~~~~~~~~~~~

A numeric literal with a prefix minus is a single token and is desugared
without ``negate``: ``-123`` stands for ``fromInteger (-123)``, not for
``negate (fromInteger 123)``. The two can differ where the positive and the
negative range of a type do: in 8-bit arithmetic -128 is representable and
+128 is not. They also differ for a type whose ``fromRational`` rounds down:
``-38.001 :: Centi`` is ``-38.01``, and ``-38.00`` in Haskell 2010.

A module that uses :ref:`its own numeric functions <rebindable-syntax>`
needs no ``negate`` in scope for a negative literal.

A negative zero is the exception: ``-0.0`` is ``negate (fromRational 0.0)``,
since a ``Rational`` has no negative zero.
