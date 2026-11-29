{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeOperators #-}

module TH_PromotedList where

import Data.Bool (Bool(False, True))
import Control.Monad (Monad(return, (>>)))
import Data.Int (Int)

import Language.Haskell.TH

$(let ty = AppT (AppT PromotedConsT (ConT ''Int))
            (AppT (AppT PromotedConsT (ConT ''Bool)) PromotedNilT)

  in  reportWarning (pprint ty) >>
        return [])

data Proxy a = Proxy

f :: Proxy (True ': $(appT (appT promotedConsT (conT 'False)) promotedNilT))
f = Proxy :: Proxy ('[True, False] :: [Bool])
