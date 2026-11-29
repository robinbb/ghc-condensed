{-# LANGUAGE GADTs #-}

module T18725b where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- type U :: Type      -- Rejected without the sig
data U where P :: forall u. E u -> U
data E (u :: U)
