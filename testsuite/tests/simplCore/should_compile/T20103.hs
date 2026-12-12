module T20103 where

import Data.Eq ((==))
import Prelude (fromInteger, maybe, error)

import Data.List (length)
import Data.Tuple (fst)
import Data.Function (($), (.))
import Data.Int (Int)
import Prelude (Num((-)))

import GHC.Stack
import qualified Data.List.NonEmpty as NE

-- foo should receive Arity=2
foo :: HasCallStack => Int -> Int
foo 0 = length . fst . (maybe (error "head: empty list") NE.head . NE.nonEmpty) $ getCallStack callStack
foo n = foo (n-1)

