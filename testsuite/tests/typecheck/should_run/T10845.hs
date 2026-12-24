{-# OPTIONS_GHC -dcore-lint #-}

import Prelude (fromInteger)
import Data.Function (($))
import System.IO (IO, putStrLn)
import GHC.Stack

f1 :: HasCallStack => CallStack
-- we can solve CallStacks in local functions from CallStacks
-- in the outer context
f1 = let y _ = callStack
     in y 0

main :: IO ()
main = do putStrLn $ prettyCallStack f1
