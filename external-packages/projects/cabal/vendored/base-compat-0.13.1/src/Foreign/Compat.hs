{-# LANGUAGE CPP #-}
{-# LANGUAGE Safe #-}
module Foreign.Compat (
  module Base
, module Marshal
) where
import Foreign as Base

import Foreign.Marshal.Compat as Marshal
