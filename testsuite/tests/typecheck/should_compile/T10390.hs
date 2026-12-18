
module T10390 where

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Prelude (Num)
import Prelude (error)

class ApPair r where
  apPair :: (forall a . (ApPair a, Num a) => Maybe a) -> Maybe r

instance (ApPair a, ApPair b) => ApPair (a,b) where
  apPair x = apPair' x

apPair' :: (ApPair b, ApPair c)
        => (forall a . (Num a, ApPair a) => Maybe a) -> Maybe (b,c)
            -- NB constraints in a different order to apPair
apPair' f =  let a = case apPair f of { Just a' -> a'; _ -> error "apPair': unexpected value" }
                 b = case apPair f of { Just b' -> b'; _ -> error "apPair': unexpected value" }
          in Just $ (a, b)
