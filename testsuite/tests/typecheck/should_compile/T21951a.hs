{-# LANGUAGE UnliftedDatatypes #-}
{-# LANGUAGE StrictData #-}
{-# LANGUAGE MagicHash #-}

module Wibble where

import GHC.Exts

data UA = UA ~(Array# Int)
