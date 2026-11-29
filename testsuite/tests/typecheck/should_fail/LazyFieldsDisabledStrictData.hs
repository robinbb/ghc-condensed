{-# LANGUAGE StrictData #-}
{-# LANGUAGE NoLazyFieldAnnotations #-}

-- | A later NoLazyFieldAnnotations overrides the implication from StrictData,
-- so ~ is rejected.
module LazyFieldsDisabledStrictData where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = A ~Int
