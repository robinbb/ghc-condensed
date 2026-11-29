{-# LANGUAGE RequiredTypeArguments #-}

module T23739_sizeOf where

import Data.Int (Int)
import Prelude (undefined)

import Foreign.Storable

sizeOfVis :: forall a -> Storable a => Int
sizeOfVis t = sizeOf (undefined :: t)