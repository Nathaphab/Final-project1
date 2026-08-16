from fastapi import FastAPI, File, UploadFile
import uvicorn
import requests
import re
import json

app = FastAPI()

TYPHOON_API_KEY = "sk-33b3Q3jMj8RgX6mrKT20ly9vT7QAePSpPIz6keX9uQY6rf6f"
TYPHOON_URL = "https://api.opentyphoon.ai/v1/ocr"

@app.get("/")
def read_root():
    return {"status": "online", "message": "Backend ร่างสกัดเลขแม่นยำ!"}

@app.post("/upload")
async def upload_receipt(file: UploadFile = File(...)):
    try:
        contents = await file.read()
        files = {'file': (file.filename, contents, file.content_type)}
        
        data = {
            'model': 'typhoon-ocr-preview',
            'prompt': 'อ่านข้อมูลจากใบเสร็จนี้ ตอบเป็นข้อความธรรมดาทีละบรรทัด ในรูปแบบ "หัวข้อ : ข้อมูล" เท่านั้น สรุปยอดรวมสุทธิมาให้ชัดเจนด้วย'
        }
        headers = {"Authorization": f"Bearer {TYPHOON_API_KEY}"}

        response = requests.post(TYPHOON_URL, headers=headers, files=files, data=data)
        
        if response.status_code == 200:
            result = response.json()
            raw_content = result['results'][0]['message']['choices'][0]['message']['content']
            
            # ทำความสะอาดข้อความ
            clean_text = raw_content.replace('```json', '').replace('```', '').strip()
            clean_text = clean_text.replace('\\n', '\n').replace('\\"', '"')

            # 🎯 ระบบดักจับตัวเลขร่างพัฒนา (ดักจับทั้ง 12,500.00 และ 12,500)
            amount = "0.00"
            
            # 1. ลองหาเลขที่มีทศนิยมก่อน (แม่นยำสุดสำหรับสลิปธนาคาร)
            decimal_amounts = re.findall(r'\d{1,3}(?:,\d{3})*\.\d{2}', clean_text)
            
            # 2. ถ้าไม่เจอ ลองหาเลขจำนวนเต็มที่มีเครื่องหมายคอมม่า (สำหรับใบเสร็จเขียนมือ)
            comma_amounts = re.findall(r'\d{1,3}(?:,\d{3})+', clean_text)
            
            all_found = decimal_amounts + comma_amounts
            
            if all_found:
                # แปลงทุกตัวเป็นตัวเลขจริงๆ แล้วหาค่าที่มากที่สุด (ซึ่งมักจะเป็นยอดรวม)
                valid_values = [float(x.replace(',', '')) for x in all_found]
                max_val = max(valid_values)
                # จัดรูปแบบกลับเป็นสตริงทศนิยม 2 ตำแหน่ง
                amount = "{:,.2f}".format(max_val)

            return {
                "status": "success",
                "data_simulated": {
                    "store": "ข้อมูลใบเสร็จ",
                    "total": amount,
                    "items": [clean_text]
                }
            }
        else:
            return {"status": "error", "data_simulated": {"store": "Error", "total": "0.00", "items": ["API Error"]}}
    except Exception as e:
        return {"status": "error", "data_simulated": {"store": "Error", "total": "0.00", "items": [str(e)]}}

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)