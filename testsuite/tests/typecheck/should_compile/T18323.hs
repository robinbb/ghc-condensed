
-- Tests SPECIAL CASE 2 in GHC.Tc.Gen.Bind.tcMonoBinds
-- See Note [Special case for non-recursive pattern bindings]
--
-- Only has a useful effect with impredicative
-- instantiation, but does no harm either

module T18323 where

import Data.Tuple (fst, snd)
import Data.Bool (Bool(True))
import Data.Function (id, (.))
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)

ids :: [forall a. a -> a]
ids = [id]

combine :: (forall a . [a] -> a)
        -> [forall a. a -> a]
        -> ((forall a . [a] -> a), [forall a. a -> a])
combine x y = (x,y)

-- This works
works = let t = combine (maybe (error "head: empty list") NE.head . NE.nonEmpty) ids
        in (fst t) (snd t) True

-- But this does not typecheck, and it could
breaks = let (x,y) = combine (maybe (error "head: empty list") NE.head . NE.nonEmpty) ids
         in x y True

-- And nor does this, but it could too
breaks2 = let (t) = combine (maybe (error "head: empty list") NE.head . NE.nonEmpty) ids
          in (fst t) (snd t) True
