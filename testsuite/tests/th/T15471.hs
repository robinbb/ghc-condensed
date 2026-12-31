{-# LANGUAGE TemplateHaskell #-}
module T15471 where

import Prelude

import T15471A


qux :: Integer -> Integer
qux = $$(test_foo)

bar y = $$(list_foo [|| y ||] )

main = print (qux 5) >> print (bar True)
