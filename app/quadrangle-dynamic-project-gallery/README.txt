FILES TO COPY

1) Copy app/page.tsx to:
   your-project/app/page.tsx

2) Copy app/api/projects/route.ts to:
   your-project/app/api/projects/route.ts

3) Your image folder structure:
   public/projects/HAL/any-name.jpg
   public/projects/GRAB/any-name.jpg
   public/projects/APOLLO/any-name.jpg
   public/projects/GXS/any-name.jpg
   public/projects/HP/any-name.jpg

You can use any image filename. Example:
   public/projects/HAL/site-photo-001.jpg
   public/projects/HAL/interior-final.png
   public/projects/HAL/work-progress.webp

The website will automatically show all images from each folder.

IMPORTANT:
After copying files, run:

   Ctrl + C
   rmdir /s /q .next
   npm run dev -- --webpack

Then hard refresh browser:
   Ctrl + F5

If it still shows old UI, you replaced the wrong file. The correct file must be:
   app/page.tsx
