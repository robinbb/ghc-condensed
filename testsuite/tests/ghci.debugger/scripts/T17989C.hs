module T17989C (foo) where

import Prelude

foo :: Int -> String
foo n = "C.foo-" <> priv n

priv :: Int -> String
priv n = "C.foo-" <> show n
