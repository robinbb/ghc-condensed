{-# LANGUAGE TemplateHaskell #-}
module T6114 where
import Control.Monad ((>>=))
import Control.Monad (Monad(return))
import Data.Eq (Eq)
import Language.Haskell.TH

$(do
   xName <- newName "x"
   instanceType <- [t| $(varT xName) |]
   _ <- reifyInstances ''Eq [instanceType]
   return []
  )
