{-# LANGUAGE TemplateHaskell #-}
module TTT where

b :: ()
b = let $([p|()|]) = () in ()

