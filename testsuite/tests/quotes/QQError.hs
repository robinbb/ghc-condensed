{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE TemplateHaskellQuotes #-}
module QQError where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (id)
import qualified Prelude (id)

main = [| [id|hello|] |]

main2 = [| [Prelude.id|hello|] |]

