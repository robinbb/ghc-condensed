module ExportSince2
  ( hello1, -- ^ @since 2.0
    hello2, -- ^ @since 2.0
    HelloTy,  -- ^ @since 2.0
    HelloClass,  -- ^ @since 2.0
  ) where

import GHC.Records (getField)

import Prelude

import ExportSince1
