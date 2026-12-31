{-# LANGUAGE MagicHash #-}
import Prelude
import GHC.Exts

main :: IO ()
main = print $ C# (indexCharOffAddr# "foo"# -9223372036854775808#)
