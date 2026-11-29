module T16326_Fail4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: Maybe a -> Maybe a -> Maybe a
foo xs ys = zipWith ((<>) :: forall a -> Maybe a -> Maybe a -> Maybe a) xs ys
