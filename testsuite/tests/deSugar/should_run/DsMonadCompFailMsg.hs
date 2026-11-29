{-# LANGUAGE MonadComprehensions #-}
import Control.Monad (Monad(return))
main = [() | (x:xs) <- return []]
