{-# LANGUAGE RequiredTypeArguments #-}

module T22326_sizeOf where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)
import Prelude (Double, undefined)

import Foreign.Storable

-- Definition:
sizeOfVis :: forall a -> Storable a => Int
sizeOfVis (type t) = sizeOf (undefined :: t)

-- Usage:
sInt    = sizeOfVis (type Int)
sDouble = sizeOfVis (type Double)
sBool   = sizeOfVis (type Bool)
sChar   = sizeOfVis (type Char)
sUnit   = sizeOfVis (type ())