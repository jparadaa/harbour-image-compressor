/*
 * hbgd.prg - Funciones básicas de GD para compresión de imágenes
 */

#pragma BEGINDUMP

#include "hbapi.h"
#include "hbapiitm.h"
#include <gd.h>
#include <stdio.h>

/* Cargar JPEG */
HB_FUNC( GDIMAGECREATEFROMJPEG )
{
    const char *filename = hb_parc(1);
    FILE *fp;
    gdImagePtr im;
    
    if( !filename ) { hb_retptr(NULL); return; }
    
    fp = fopen(filename, "rb");
    if( !fp ) { hb_retptr(NULL); return; }
    
    im = gdImageCreateFromJpeg(fp);
    fclose(fp);
    hb_retptr(im);
}

/* Cargar PNG */
HB_FUNC( GDIMAGECREATEFROMPNG )
{
    const char *filename = hb_parc(1);
    FILE *fp;
    gdImagePtr im;
    
    if( !filename ) { hb_retptr(NULL); return; }
    
    fp = fopen(filename, "rb");
    if( !fp ) { hb_retptr(NULL); return; }
    
    im = gdImageCreateFromPng(fp);
    fclose(fp);
    hb_retptr(im);
}

/* Cargar GIF */
HB_FUNC( GDIMAGECREATEFROMGIF )
{
    const char *filename = hb_parc(1);
    FILE *fp;
    gdImagePtr im;
    
    if( !filename ) { hb_retptr(NULL); return; }
    
    fp = fopen(filename, "rb");
    if( !fp ) { hb_retptr(NULL); return; }
    
    im = gdImageCreateFromGif(fp);
    fclose(fp);
    hb_retptr(im);
}

/* Crear imagen TrueColor */
HB_FUNC( GDIMAGECREATETRUECOLOR )
{
    int sx = hb_parni(1);
    int sy = hb_parni(2);
    gdImagePtr im = gdImageCreateTrueColor(sx, sy);
    hb_retptr(im);
}

/* Guardar JPEG con calidad */
HB_FUNC( GDIMAGEJPEG )
{
    gdImagePtr im = (gdImagePtr)hb_parptr(1);
    const char *filename = hb_parc(2);
    int quality = hb_parni(3);
    FILE *fp;
    
    if( !im || !filename ) { hb_retl(HB_FALSE); return; }
    
    if( quality <= 0 || quality > 100 ) quality = -1;
    
    fp = fopen(filename, "wb");
    if( !fp ) { hb_retl(HB_FALSE); return; }
    
    gdImageJpeg(im, fp, quality);
    fclose(fp);
    hb_retl(HB_TRUE);
}

/* Redimensionar con interpolación */
HB_FUNC( GDIMAGECOPYRESAMPLED )
{
    gdImagePtr dst = (gdImagePtr)hb_parptr(1);
    gdImagePtr src = (gdImagePtr)hb_parptr(2);
    int dstX = hb_parni(3);
    int dstY = hb_parni(4);
    int srcX = hb_parni(5);
    int srcY = hb_parni(6);
    int dstW = hb_parni(7);
    int dstH = hb_parni(8);
    int srcW = hb_parni(9);
    int srcH = hb_parni(10);
    
    if( dst && src )
    {
        gdImageCopyResampled(dst, src, dstX, dstY, srcX, srcY, 
                             dstW, dstH, srcW, srcH);
    }
}

/* Obtener ancho */
HB_FUNC( GDIMAGESX )
{
    gdImagePtr im = (gdImagePtr)hb_parptr(1);
    hb_retni(im ? gdImageSX(im) : 0);
}

/* Obtener alto */
HB_FUNC( GDIMAGESY )
{
    gdImagePtr im = (gdImagePtr)hb_parptr(1);
    hb_retni(im ? gdImageSY(im) : 0);
}

/* Destruir imagen */
HB_FUNC( GDIMAGEDESTROY )
{
    gdImagePtr im = (gdImagePtr)hb_parptr(1);
    if( im ) gdImageDestroy(im);
}

#pragma ENDDUMP