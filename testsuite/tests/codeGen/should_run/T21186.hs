import Data.Eq ((==))
import Prelude (fromInteger, negate)
import Prelude (error)
import Data.String (String)
import System.IO (putStrLn)
import Data.Int

f :: Int32 -> String
f (-5) = "hello"
f (-4) = "world"
f (-3) = "figs"
f (-2) = "sparkle"
f (-1) = "ficus"
f (0) = "wombat"
f (1) = "turtle"
f _ = error "f: unexpected argument"
{-# NOINLINE f #-}

main = putStrLn (f (-5))
