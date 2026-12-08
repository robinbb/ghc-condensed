{-# LANGUAGE MagicHash #-}

import Control.Monad ((>>))
import System.IO (IO, print, putStrLn)
import GHC.Num.BigNat
import GHC.Num.Primitives
import GHC.Exts
import Control.Exception
import Prelude (error)

main :: IO ()
main = do
   foo  `catch` \case DivideByZero -> putStrLn "Caught DivideByZero exception in foo"
                      _ -> error "main: unexpected value"
   foo2 `catch` \case DivideByZero -> putStrLn "Caught DivideByZero exception in foo2"
                      _ -> error "main: unexpected value"

foo2 = case raiseDivZero of
   I# _ -> print "NOPE"

foo :: IO ()
foo = print (W# (bigNatRemWord# (bigNatOne# void#) 0##))
