{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell #-}
module T12411 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pure @Q []
