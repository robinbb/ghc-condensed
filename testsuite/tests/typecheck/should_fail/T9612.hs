{-# LANGUAGE FunctionalDependencies #-}
module T9612 where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Prelude (error)
import Control.Monad (Monad(return))
import Data.Eq (Eq)
import Data.Int (Int)
import Data.Monoid
import Control.Monad.Trans.Writer.Lazy( Writer, WriterT )
import Data.Functor.Identity( Identity )

class (Monoid w, Monad m) => MonadWriter w m | m -> w where
    writer :: (a,w) -> m a
    tell   :: w -> m ()
    listen :: m a -> m (a, w)
    pass   :: m (a, w -> w) -> m a
    writer = error "writer: not implemented"
    tell = error "tell: not implemented"
    listen = error "listen: not implemented"
    pass = error "pass: not implemented"

f ::(Eq a) => a -> (Int, a) -> Writer [(Int, a)] (Int, a)
f y (n,x) {- | y == x    = return (n+1, x)
             | otherwise = -}
   = do tell (n,x)
        return (1,y)


instance (Monoid w, Monad m) => MonadWriter w (WriterT w m) where
