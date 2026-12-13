{-# LANGUAGE NoRequiredTypeArguments #-}

module T22326_fail_ext2 where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy)

-- Using visible forall in the type of a term is only possible
-- with the RequiredTypeArguments extension, which is disabled
-- in this module.
f :: forall x -> Proxy x
f = f