{-# LANGUAGE TemplateHaskell #-}
module TH where

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE


spliceMe = [| (\xs -> maybe (error "tail: empty list") NE.tail (NE.nonEmpty xs) ++ maybe (error "init: empty list") NE.init (NE.nonEmpty xs)) |]
