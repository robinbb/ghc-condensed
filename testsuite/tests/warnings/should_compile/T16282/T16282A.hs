-- To ensure we miss the mapM specialization we:
-- * Prevent a unfolding with NOINLINE
-- * Turn of dicts-strict, to keep a dictionary as argument.

{-# OPTIONS_GHC -fno-dicts-strict #-}

module T16282A where

import Prelude (fromInteger)

import Data.Function (($), (.))
import Control.Monad (Monad(return, (>>)))
import Data.Foldable (Foldable)
import Data.Ord (Ord((>)))
import Data.Int (Int)
import Text.Show (Show(showsPrec), showParen, showString, shows)
import qualified Prelude (Foldable(foldr))

import Data.Map as M (Map, toList)

newtype MyMap v = MyMap (Map Int v)

instance (Show a) => Show (MyMap a) where
  showsPrec d (MyMap m)  = showParen (d > 10) $
    showString "fromList " . shows (M.toList m)

{-# NOINLINE myMapM_ #-}
myMapM_ :: (Foldable t, Monad m) => (a -> m b) -> t a -> m ()
myMapM_ f = Prelude.foldr c (return ())
  -- See Note [List fusion and continuations in 'c']
  where c x k = f x >> k
        {-# INLINE c #-}
