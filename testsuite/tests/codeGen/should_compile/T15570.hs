{-# LANGUAGE MagicHash #-}
import Data.Function (($))
import System.IO (IO, print)
import GHC.Exts

main :: IO ()
main = print $ C# (indexCharOffAddr# "foo"# -9223372036854775808#)
