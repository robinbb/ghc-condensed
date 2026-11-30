-- |
-- Module:      Servant.Swagger.Test
-- License:     BSD3
-- Maintainer:  Nickolay Kudasov <nickolay@getshoptv.com>
-- Stability:   experimental
--
-- Automatic tests for servant API against Swagger spec.
module Servant.Swagger.Test
  ( validateEveryToJSON
  , validateEveryToJSONWithPatternChecker
  )
where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Servant.Swagger.Internal.Test
