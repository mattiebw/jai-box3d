# Box3D bindings for Jai

These are some basic Box3D bindings for Jai. Since Box3D is a C library, generating them is super simple 
thanks to the Bindings_Generator.

Right now, they're based on Box3D commit [042be58](https://github.com/erincatto/box3d/commit/042be585b58d7eebcafecb287053d2448c116b06).

At the moment, there's only windows binaries. If you can provide binaries for Linux and MacOS
(at the correct version), you can add them to the bin folder and add the needed declarations at
the top of ``generate_bindings`` in ``generate.jai``. You should also uncomment the relevant 
lines in ``module.jai``.
