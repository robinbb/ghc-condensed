{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE TemplateHaskellQuotes #-}
module QQError where

import Prelude

import qualified Prelude (id)

main = [| [id|hello|] |]

main2 = [| [Prelude.id|hello|] |]

