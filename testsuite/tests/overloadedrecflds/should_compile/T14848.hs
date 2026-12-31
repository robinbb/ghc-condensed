{-# language TemplateHaskell #-}

module T14848 where
import Prelude

data A = A {x :: Int, y :: String}
a = A 3 "test"
test = $([e|case a of A {x = b} -> b|])
