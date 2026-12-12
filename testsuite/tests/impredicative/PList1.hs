
module PList1 where
import Data.List (reverse, (++))
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error, (.))
-- Polymorphic lists 1: requires smart-app-res

type Sid = forall a . a -> a

ids :: [Sid]
ids = []

-- requires smart-app-res
test0 :: [Sid]
test0 = (\x->x) : ids

test1 :: [Sid]  -- SLPJ added
test1 = ids ++ test0

test2 :: [Sid]
test2 = maybe (error "tail: empty list") NE.tail (NE.nonEmpty test1)


test3 :: [Sid]  -- SLPJ added
test3 = reverse test2
test4 = ((maybe (error "tail: empty list") NE.tail . NE.nonEmpty)::([Sid]->[Sid])) test2

test5 = ((maybe (error "head: empty list") NE.head . NE.nonEmpty)::([Sid]->Sid)) test2
