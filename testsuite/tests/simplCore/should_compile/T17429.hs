{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE TypeFamilies #-}

module T17429
  ( zoomAcceptor
  ) where

import Data.Tuple (fst)
import Data.Function (const, id, ($), (.))
import Data.Functor (Functor(fmap), (<$>))
import Data.Int (Int)
import Prelude (type (~))

type Zoom m = ( m ~ Emitter Int )

zoomAcceptor :: Zoom m => Emitter w a -> m w
zoomAcceptor = fmap id . zoomEmitter

zoomEmitter :: Emitter w a -> Emitter b w
zoomEmitter (Emitter go) =
  Emitter $ const ([], fst $ go ())

newtype Emitter w a = Emitter (() -> ([w], [a]))

instance Functor (Emitter w) where
  fmap f (Emitter go) = Emitter mapped
    where
    {-# INLINE mapped #-}
    mapped _ = fmap f <$> go ()
