{-# LANGUAGE MonadComprehensions #-}
import Control.Monad (fail, (>>=))
import Control.Monad (Monad(return))
main = [() | (x:xs) <- return []]
