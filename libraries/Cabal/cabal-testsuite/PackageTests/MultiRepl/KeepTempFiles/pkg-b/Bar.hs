module Bar (foo, bar) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foo (foo)

bar :: String
bar = "foo is " <> show foo
