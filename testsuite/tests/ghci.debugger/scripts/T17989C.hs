module T17989C (foo) where

import Data.Int (Int)
import Data.String (String)
import Data.Semigroup (Semigroup((<>)))
import Text.Show (Show(show))

foo :: Int -> String
foo n = "C.foo-" <> priv n

priv :: Int -> String
priv n = "C.foo-" <> show n
