-- !!! Illegally giving methods in a pattern binding (for no v good reason...)

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = MkFoo Int

instance Eq Foo where
    ((==), (/=)) = (\x -> \y -> True, \x -> \y -> False)
