CREATE DATABASE IF NOT EXISTS Hospital_DB;
USE Hospital_DB;

CREATE TABLE Patients (
    PatientID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Phone VARCHAR(15),
    TotalDebt DECIMAL(18, 2) DEFAULT 0
);

INSERT INTO Patients (PatientID, FullName, Phone, TotalDebt) VALUES
(101, 'Nguyen Van A', '0912345678', 500000),
(102, 'Tran Thi B', '0988888888', 0),
(103, 'Le Van C', '0977777777', 1250000);

-- 2. Tạo Stored Procedure
DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_PatientID INT,
    IN p_Phone VARCHAR(15),
    OUT p_TotalDebt DECIMAL(18, 2),
    OUT p_Message VARCHAR(255)
)
BEGIN
    -- Mặc định ban đầu
    SET p_TotalDebt = 0;

    -- Kịch bản 1: Cả hai đầu vào đều trống
    IF p_PatientID IS NULL AND p_Phone IS NULL THEN
        SET p_Message = 'Lỗi: Vui lòng nhập Mã bệnh nhân hoặc Số điện thoại để tra cứu!';
    
    -- Trường hợp tra cứu theo ID
    ELSEIF p_PatientID IS NOT NULL THEN
        IF EXISTS (SELECT 1 FROM Patients WHERE PatientID = p_PatientID) THEN
            SELECT TotalDebt INTO p_TotalDebt FROM Patients WHERE PatientID = p_PatientID;
            SET p_Message = 'Tìm thấy thông tin theo Mã bệnh nhân.';
        ELSE
            SET p_Message = 'Không tìm thấy bệnh nhân với Mã này.';
        END IF;

    -- Trường hợp tra cứu theo Phone (nếu ID trống)
    ELSE
        IF EXISTS (SELECT 1 FROM Patients WHERE Phone = p_Phone) THEN
            SELECT TotalDebt INTO p_TotalDebt FROM Patients WHERE Phone = p_Phone;
            SET p_Message = 'Tìm thấy thông tin theo Số điện thoại.';
        ELSE
            SET p_Message = 'Không tìm thấy bệnh nhân với Số điện thoại này.';
        END IF;
    END IF;
END //

DELIMITER ;

-- Test 1: Chỉ truyền ID (Kỳ vọng: Thấy nợ 500k)
CALL GetPatientDebt(101, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- Test 2: Chỉ truyền Phone (Kỳ vọng: Thấy nợ 0đ)
CALL GetPatientDebt(NULL, '0988888888', @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- Test 3: Truyền cả hai đều NULL (Kỳ vọng: Báo lỗi chặn sập server)
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- Test 4: Truyền dữ liệu không tồn tại (Kỳ vọng: Nợ = 0, Báo không tìm thấy)
CALL GetPatientDebt(999, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;
-- Em đã làm lại !!!!!!!!!!!!!!!!!!!!!!!!!!!!