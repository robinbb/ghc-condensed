{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C t where
  meth :: t ()

$( const mempty (meth :: forall t. C t => t ()) )
