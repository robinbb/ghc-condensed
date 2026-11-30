{-# Language TemplateHaskell #-}
module T11046_helper where
import Control.Monad ((>>=))
import Data.Maybe (Maybe(Just, Nothing))
import Control.Monad (Monad(return), MonadFail(fail))
import Data.String (String)
import Language.Haskell.TH

check :: String -> Q [Dec]
check x = do mb <- lookupTypeName x
             case mb of
               Nothing -> fail "Bug #11046 is still present."
               Just _  -> return []
