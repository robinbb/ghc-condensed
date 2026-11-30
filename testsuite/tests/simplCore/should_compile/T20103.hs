module T20103 where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (head, length)
import Data.Tuple (fst)
import Data.Function (($), (.))
import Data.Int (Int)
import Prelude (Num((-)))

import GHC.Stack

-- foo should receive Arity=2
foo :: HasCallStack => Int -> Int
foo 0 = length . fst . head $ getCallStack callStack
foo n = foo (n-1)

