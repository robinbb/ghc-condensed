module Options (opts) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Aeson.Types

opts :: Options
opts = defaultOptions
       { sumEncoding = ObjectWithSingleField
       }
