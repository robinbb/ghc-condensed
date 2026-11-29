module RecordDotSyntaxA where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = Foo { foo :: Int } deriving Show

n :: Foo
n = Foo {foo = 2}
