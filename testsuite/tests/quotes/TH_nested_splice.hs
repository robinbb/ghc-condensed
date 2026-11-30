{-# LANGUAGE TemplateHaskellQuotes #-}
module TH_nested_splice where

import Prelude (fromInteger)

a = [| 5 |]

b = [| $(a) |]

c = [|| 5 ||]

d = [|| $$(c) ||]
