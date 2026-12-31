{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude

import Language.Haskell.TH

$( [d| g = 0
       h = $( return $ LamE [VarP (mkName "g")] (AppE (AppE (VarE 'const) (VarE 'g)) (VarE (mkName "g"))) ) |] )
         -- The 'g should bind to the g=0 definition; the lambda's own g
         -- is used (an unused pattern variable is an error) through const

-- Should print 0, not 1!
main = print (h 1)
