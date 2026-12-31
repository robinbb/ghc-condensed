module A where
import Prelude
import B

foo :: String
foo = f "bc"
{-# NOINLINE foo #-}
