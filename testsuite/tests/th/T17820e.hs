{-# LANGUAGE TemplateHaskell, TypeFamilies #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family F a

data instance F () = C ()

$( const mempty C )
