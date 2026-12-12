{-# LANGUAGE TemplateHaskell #-}
module T7918A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import Language.Haskell.TH.Quote

qq = QuasiQuoter {
         quoteExp  = \str -> case str of
                                "e1" -> [| True |]
                                "e2" -> [| id True |]
                                "e3" -> [| True || False |]
                                "e4" -> [| False |]
                                _ -> error "quoteExp: unexpected value"
       , quoteType = \str -> case str of
                                "t1" -> [t| Bool |]
                                "t2" -> [t| Maybe Bool |]
                                "t3" -> [t| Either Bool Int |]
                                "t4" -> [t| Int |]
                                _ -> error "quoteExp: unexpected value"
       , quotePat  = let x = VarP (mkName "_x")
                         y = VarP (mkName "_y")
                     in \str -> case str of
                                  "p1" -> return $ x
                                  "p2" -> return $ ConP 'Just [] [x]
                                  "p3" -> return $ TupP [x, y]
                                  "p4" -> return $ y
                                  _ -> error "y: unexpected value"
       , quoteDec  = undefined
       }
