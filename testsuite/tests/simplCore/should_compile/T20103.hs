module T20103 where

import Prelude

import GHC.Stack
import qualified Data.List.NonEmpty as NE

-- foo should receive Arity=2
foo :: HasCallStack => Int -> Int
foo 0 = length . fst . (maybe (error "head: empty list") NE.head . NE.nonEmpty) $ getCallStack callStack
foo n = foo (n-1)

