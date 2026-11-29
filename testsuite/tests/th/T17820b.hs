{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

data D = C { f :: () }

$( const mempty f )
