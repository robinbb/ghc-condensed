module A where
import Data.String (String)
import B

foo :: String
foo = f "bc"
{-# NOINLINE foo #-}
