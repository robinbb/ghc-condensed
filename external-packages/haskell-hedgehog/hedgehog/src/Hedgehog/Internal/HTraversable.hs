{-# OPTIONS_HADDOCK not-home #-}
module Hedgehog.Internal.HTraversable (
    HTraversable(..)
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- | Higher-order traversable functors.
--
-- /Deprecated in favor of 'TraversableB' which can be derived using "GHC.Generics"/
--
class HTraversable t where
  htraverse :: Applicative f => (forall a. g a -> f (h a)) -> t g -> f (t h)

{-#
  DEPRECATED HTraversable
  "Replace with Hedgehog.TraversableB (defined in Data.Functor.Barbie) which can be derived automatically using GHC.Generics"
#-}
