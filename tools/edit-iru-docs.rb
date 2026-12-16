#!/usr/bin/env ruby
# frozen_string_literal: true
# The users guide after the incomplete-record-updates deletion: the count
# of former warnings, the -Wall list, the incomplete-patterns prose, the
# flag's entry turned into prose under its label, the partial-fields and
# max-uncovered-patterns cross-references, the GHCi example. Exact
# replacements; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def rep(path, old, new)
  s = File.read(path)
  n = s.scan(old).size
  abort "#{path}: #{n} matches for #{old[0, 60].inspect}" unless n == 1
  File.write(path, s.sub(old) { new })
end
p = 'docs/users_guide/using-warnings.rst'
rep p, "Fifteen former warnings are plain errors in this compiler and have no\n", "Sixteen former warnings are plain errors in this compiler and have no\n"
rep p, <<-'OLD', <<-'NEW'
method or an associated type (see :ref:`missing methods <missing-methods>`)
and a record selector applied where it may fail (see
:ref:`incomplete record selectors <incomplete-record-selectors>`).
OLD
method or an associated type (see :ref:`missing methods <missing-methods>`),
a record selector applied where it may fail (see
:ref:`incomplete record selectors <incomplete-record-selectors>`) and a
record update that may fail (see
:ref:`incomplete record updates <incomplete-record-updates>`).
NEW
rep p, "        * :ghc-flag:`-Wincomplete-record-updates`\n", ''
rep p, <<-'OLD', <<-'NEW'
``-Wincomplete-uni-patterns`` used to warn about; that flag and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist either.
Only a record update that can fail is still a warning, under
:ghc-flag:`-Wincomplete-record-updates`. A match that is complete only
by an invariant the compiler cannot see gets a final alternative that
OLD
``-Wincomplete-uni-patterns`` used to warn about; that flag and its
``-Wno-``, ``-Werror=`` and ``-Wwarn=`` forms no longer exist either.
A record update that can fail is an error too (see
:ref:`incomplete record updates <incomplete-record-updates>`). A match
that is complete only by an invariant the compiler cannot see gets a
final alternative that
NEW
rep p, <<-'OLD', <<-'NEW'
.. ghc-flag:: -Wincomplete-record-updates
    :shortdesc: warn when a record update could fail
    :type: dynamic
    :reverse: -Wno-incomplete-record-updates
    :category:

    :since: 6.4

    .. index::
       single: incomplete record updates, warning
       single: record updates, incomplete

    The function ``f`` below will fail when applied to ``Bar``, so the
    compiler will emit a warning about this when
    :ghc-flag:`-Wincomplete-record-updates` is enabled. ::

        data Foo = Foo { x :: Int }
                 | Bar

        f :: Foo -> Foo
        f foo = foo { x = 6 }

    This option isn't enabled by default because it can be very noisy,
    and it often doesn't indicate a bug in the program.
OLD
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
NEW
rep p, <<-'OLD', <<-'NEW'
    A use of such a field's selector that may fail is an error at the
    use site (see :ref:`incomplete record selectors
    <incomplete-record-selectors>`); the related warning
    :ghc-flag:`-Wincomplete-record-updates` reports at update sites
    rather than definition sites.
OLD
    A use of such a field's selector that may fail is an error at the
    use site (see :ref:`incomplete record selectors
    <incomplete-record-selectors>`), as is an update through the field
    that may fail (see :ref:`incomplete record updates
    <incomplete-record-updates>`); this warning reports the definition
    site.
NEW
p = 'docs/users_guide/using-optimisation.rst'
rep p, <<-'OLD', <<-'NEW'
    Maximum number of unmatched patterns to be shown in the error for a
    non-exhaustive match (see :ref:`incomplete patterns <incomplete-patterns>`)
    and in the warnings of :ghc-flag:`-Wincomplete-record-updates`.
OLD
    Maximum number of unmatched patterns to be shown in the error for a
    non-exhaustive match (see :ref:`incomplete patterns <incomplete-patterns>`),
    a record update that may fail included.
NEW
p = 'docs/users_guide/ghci.rst'
rep p, "    ghci> :set -Wno-incomplete-record-updates -XMultiWayIf\n", "    ghci> :set -Wno-name-shadowing -XMultiWayIf\n"
puts 'docs edited'
