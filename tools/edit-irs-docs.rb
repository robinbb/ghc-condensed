#!/usr/bin/env ruby
# frozen_string_literal: true
# The users guide edits for the incomplete-record-selectors removal.
R = File.expand_path('..', __dir__)
def edit(path, pairs)
  full = File.join(R, path)
  text = File.read(full)
  pairs.each do |old, new|
    n = text.scan(old).size
    abort "#{path}: #{n} matches for #{old.inspect[0, 70]}" unless n == 1
    text = text.sub(old, new)
  end
  File.write(full, text)
  puts "edited #{path} (#{pairs.size})"
end

entry = <<-'RST'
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
RST

edit('docs/users_guide/using-warnings.rst', [
  ["Fourteen former warnings are plain errors in this compiler and have no\n",
   "Fifteen former warnings are plain errors in this compiler and have no\n"],
  [":ref:`missing fields <missing-fields>`) and an instance that leaves out a\n" \
   "method or an associated type (see :ref:`missing methods <missing-methods>`).\n",
   ":ref:`missing fields <missing-fields>`), an instance that leaves out a\n" \
   "method or an associated type (see :ref:`missing methods <missing-methods>`)\n" \
   "and a record selector applied where it may fail (see\n" \
   ":ref:`incomplete record selectors <incomplete-record-selectors>`).\n"],
  ["        * :ghc-flag:`-Wincomplete-record-selectors`\n", ''],
  [".. ghc-flag:: -Wincomplete-record-selectors\n" \
   "    :shortdesc: warn when a record selector application could fail\n" \
   "    :type: dynamic\n" \
   "    :reverse: -Wno-incomplete-record-selectors\n" \
   "    :category:\n" \
   "\n" \
   "    :since: 9.10\n" \
   "\n" \
   "    .. index::\n" \
   "        single: incomplete record selectors, warning\n" \
   "        single: record selectors, incomplete\n" \
   "\n" \
   "    When a record selector is applied to a constructor that does not\n" \
   "    contain that field, it will produce an error. For example ::\n" \
   "\n" \
   "        data T = T1 | T2 { x :: Int }\n" \
   "\n" \
   "        f :: T -> Int\n" \
   "        f a = x a -- `f T1` will fail\n" \
   "\n" \
   "        g1 :: HasField \"x\" t Int => t -> Int\n" \
   "        g1 a = 1 + getField @\"x\" a\n" \
   "\n" \
   "        g2 :: T -> Int\n" \
   "        g2 a = g1 a + 2 -- `g2 T1` will fail as well\n" \
   "\n" \
   "    The warning warns about cases like that. It also takes into account\n" \
   "    previously pattern-matched cases, for example ::\n" \
   "\n" \
   "        d :: T -> Int\n" \
   "        d T1 = 0\n" \
   "        d a = x a -- would not warn\n" \
   "\n", entry + "\n"],
  ["    Related warnings are :ghc-flag:`-Wincomplete-record-selectors` and\n" \
   "    :ghc-flag:`-Wincomplete-record-updates`,\n" \
   "    which warn at use sites rather than definition sites.\n",
   "    A use of such a field's selector that may fail is an error at the\n" \
   "    use site (see :ref:`incomplete record selectors\n" \
   "    <incomplete-record-selectors>`); the related warning\n" \
   "    :ghc-flag:`-Wincomplete-record-updates` reports at update sites\n" \
   "    rather than definition sites.\n"]
])
