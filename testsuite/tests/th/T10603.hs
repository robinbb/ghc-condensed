{-# LANGUAGE TemplateHaskell #-}

module T10603 where

import Prelude

main = print $ $([| case Just 'a' of Just a -> Just ((\x -> x) a) |])
