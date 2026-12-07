-- Test that duplicate record fields work with TemplateHaskell

{-# LANGUAGE TemplateHaskell #-}

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)
import Data.List ((++))
import Data.Maybe (Maybe(Nothing))
import Control.Monad (Monad(return))
import Data.Int (Int)
import System.IO (print, putStrLn)
import Prelude (error)
import Language.Haskell.TH
import Language.Haskell.TH.Syntax

-- Splice in a datatype with field...
$(return [DataD [] (mkName "R") [] Nothing
  [RecC (mkName "MkR") [( mkName "foo"
                        , Bang NoSourceUnpackedness NoSourceStrictness
                        , ConT ''Int
                        )]] []])

-- New TH story means reify only sees R if we do this:
$(return [])

-- ... and check that we can inspect it
main = do  putStrLn $(do { info <- reify ''R
                         ; case info of
                             TyConI (DataD _ _ _ _ [RecC _ [(n, _, _)]] _) ->
                                 do { info' <- reify n
                                    ; lift (pprint info ++ "\n" ++ pprint info')
                                    }
                             _ -> error "unexpected result of reify"
                         })
           putStrLn $(do { info <- reify 'foo
                         ; case info of
                             VarI n _ _ ->
                                 do { info' <- reify n
                                    ; lift (pprint info ++ "\n" ++ pprint info')
                                    }
                             _ -> error "main: unexpected value"
                         })
           print (foo (MkR { foo = 42 }))
