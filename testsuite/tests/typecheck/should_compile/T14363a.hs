module T14363a where

import Prelude

import Data.Coerce

contra :: (a -> b) -> (f b -> f a)
contra = undefined

foo _ = [coerce, contra]
