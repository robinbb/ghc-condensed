
-- Check that although 'index' is apparently only used
-- unqualified, we nevertheless do not get a redundant-import warning
--   #3776

module T3776 where

import Prelude (Float, error)

import qualified Data.Ix( Ix(index, range, inRange) )

instance Data.Ix.Ix Float where
  index = error "urk"
  range = error "range: not implemented"
  inRange = error "inRange: not implemented"
