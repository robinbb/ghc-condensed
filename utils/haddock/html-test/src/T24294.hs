module T24294 where

import GHC.Records (getField)

import Prelude

import qualified Data.List

-- | 'unfoldr' needs to link to local definition and not to 'Data.List.unfoldr'
unfoldr = undefined
