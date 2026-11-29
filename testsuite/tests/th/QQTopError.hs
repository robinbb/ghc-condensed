{-# LANGUAGE QuasiQuotes #-}
module QQTopError where

import Prelude  -- prelude-imports: no dump; list the names by hand

main = [id|hello|]

main2 = [Prelude.id|hello|]

